import Foundation

/// Adds up the digests of all transcripts into what the stats and past agents panels show.
nonisolated struct HistoryBuilder {
    private static let daysShown = 14

    private struct SubagentRun {
        var name: String
        var lastReply: Date
    }

    private let dayMath = DayMath()
    private let today: Date
    /// The days shown, oldest first.
    private let window: [Date]

    private var sessions: [String: PastSession] = [:]
    private var subagents: [String: [SubagentRun]] = [:]
    private var days: [Date: DayUsage]
    private var sessionsByDay: [Date: Set<String>] = [:]
    private var tokensByModel: [String: Int] = [:]
    private var activeDays: Set<Date> = []

    // Forked and resumed sessions repeat replies from the original. Each reply belongs to one session,
    // and a session that owns nothing is just a copy.
    private var countedReplies: Set<String> = []
    private var owners: Set<String> = []

    private init(today: Date) {
        let dayMath = dayMath
        self.today = today
        window = (0..<Self.daysShown).reversed().map { dayMath.day(today, minus: $0) }
        days = Dictionary(uniqueKeysWithValues: window.map { ($0, DayUsage(day: $0)) })
    }

    /// `subagentName` looks up what the subagent with this transcript was called.
    static func history(
        from digests: [URL: TranscriptDigest], today: Date, subagentName: (URL) -> String
    ) -> History {
        var builder = HistoryBuilder(today: today)
        // The fullest transcript goes first, so it becomes the owner of any repeated replies.
        let fullestFirst = digests.filter { !$0.value.replies.isEmpty }
            .sorted { ($1.value.replies.count, $0.key.path) < ($0.value.replies.count, $1.key.path) }
        for (url, digest) in fullestFirst { builder.add(digest, at: url, subagentName: subagentName) }
        return builder.finish()
    }

    private mutating func add(_ digest: TranscriptDigest, at url: URL, subagentName: (URL) -> String) {
        let parent = Self.parentSession(ofSubagentAt: url)
        let id = parent ?? url.deletingPathExtension().lastPathComponent
        let lastReply = digest.replies.values.map(\.time).max() ?? .distantPast

        var session = sessions[id] ?? PastSession(
            id: id, title: "", folder: digest.folder ?? "", lastActive: .distantPast, outputTokens: 0)
        if parent == nil {
            session.title = digest.title ?? digest.lastPrompt ?? ""
            session.folder = digest.folder ?? session.folder
            session.lastPrompt = digest.lastPrompt
        } else {
            subagents[id, default: []].append(SubagentRun(name: subagentName(url), lastReply: lastReply))
        }
        session.lastActive = max(session.lastActive, lastReply)
        for (replyID, reply) in digest.replies where countedReplies.insert(replyID).inserted {
            owners.insert(id)
            session.outputTokens += reply.outputTokens
            count(reply, in: id)
        }
        sessions[id] = session
    }

    private mutating func count(_ reply: TranscriptDigest.Reply, in sessionID: String) {
        let day = dayMath.startOfDay(reply.time)
        activeDays.insert(day)
        guard days[day] != nil else { return }
        days[day]?.outputTokens += reply.outputTokens
        days[day]?.replies += 1
        sessionsByDay[day, default: []].insert(sessionID)
        tokensByModel[reply.model, default: 0] += reply.outputTokens
    }

    private func finish() -> History {
        History(
            sessions: sessions.values
                .filter { owners.contains($0.id) }
                .map(completed)
                .sorted { $0.lastActive > $1.lastActive },
            days: window.compactMap { day in
                var usage = days[day]
                usage?.sessions = sessionsByDay[day]?.count ?? 0
                return usage
            },
            models: tokensByModel
                .map { ModelUsage(model: $0.key, outputTokens: $0.value) }
                .sorted { $0.outputTokens > $1.outputTokens },
            streak: streak)
    }

    private func completed(_ session: PastSession) -> PastSession {
        var session = session
        if session.title.isEmpty { session.title = "Untitled session" }
        session.subagents = (subagents[session.id] ?? [])
            .sorted { $0.lastReply < $1.lastReply }
            .map(\.name)
        return session
    }

    /// Days in a row with activity. A streak survives until a full day is missed, so it may end yesterday.
    private var streak: Int {
        var length = 0
        var day = activeDays.contains(today) ? today : dayMath.day(today, minus: 1)
        while activeDays.contains(day) {
            length += 1
            day = dayMath.day(day, minus: 1)
        }
        return length
    }

    /// Subagent transcripts are at <session>/subagents/<agent>.jsonl.
    private static func parentSession(ofSubagentAt url: URL) -> String? {
        let parts = url.pathComponents
        return parts.lastIndex(of: "subagents").map { parts[$0 - 1] }
    }
}
