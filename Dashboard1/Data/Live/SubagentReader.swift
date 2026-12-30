import Foundation

/// Reads the helpers an agent has started.
nonisolated struct SubagentReader {
    /// What a subagent was started with. Never changes, so it is read once.
    private struct Assignment {
        var name: String
        var kind: String
        var prompt: String?
        var startedAt: Date
    }

    /// A subagent that was killed never ends its turn, so this much silence also counts as finished.
    private static let silenceLimit: TimeInterval = 30 * 60
    /// The task is in the first user line, which comes after a few lines of bookkeeping.
    private static let maximumLinesBeforeTask = 20

    private var assignments: [URL: Assignment] = [:]
    private var descriptions = JSONFileReader()
    private var activities = ActivityReader()

    /// Oldest first, leaving out those last active before the session was opened.
    mutating func subagents(ofTranscript transcript: URL, since start: Date) -> [Subagent] {
        FileManager.default.files(in: ClaudeFolder.subagents(ofTranscript: transcript), withExtension: "jsonl")
            .compactMap { subagent(at: $0, since: start) }
            .sorted { $0.startedAt < $1.startedAt }
    }

    private mutating func subagent(at url: URL, since start: Date) -> Subagent? {
        guard let file = FileInfo(url), file.modified >= start else { return nil }
        let assignment = assignment(of: url, created: file.created)
        var activity = activities.activity(in: url, isSubagent: true)
        activity.prompt = assignment.prompt
        let isSilent = file.modified.timeIntervalSinceNow <= -Self.silenceLimit
        return Subagent(
            id: url.deletingPathExtension().lastPathComponent,
            name: assignment.name,
            kind: assignment.kind,
            isRunning: !activity.endedTurn && !isSilent,
            startedAt: assignment.startedAt,
            lastActive: file.modified,
            activity: activity)
    }

    private mutating func assignment(of url: URL, created: Date) -> Assignment {
        if let known = assignments[url] { return known }
        let description = descriptions.read(ClaudeFolder.description(ofSubagent: url))
        var assignment = Assignment(
            name: SubagentName.name(in: description),
            kind: description?["agentType"] as? String ?? "",
            startedAt: created)
        guard let task = Self.firstUserLine(of: url) else { return assignment }

        assignment.prompt = Self.text(of: task)
        assignment.startedAt = JSON.date(task["timestamp"]) ?? created
        // Remember it only once complete, because both files may still be being written.
        if description != nil { assignments[url] = assignment }
        return assignment
    }

    private static func firstUserLine(of url: URL) -> JSONObject? {
        var found: JSONObject?
        var visited = 0
        Transcript(url)?.forEachLine { line in
            if line.mayBe([.user]), let row = line.parse(), TranscriptLine.Kind(row) == .user { found = row }
            visited += 1
            return found == nil && visited <= maximumLinesBeforeTask ? .next : .stop
        }
        return found
    }

    /// The content is either plain text or a list of blocks.
    private static func text(of row: JSONObject) -> String? {
        let content = (row["message"] as? JSONObject)?["content"]
        let blocks = content as? [JSONObject] ?? []
        return content as? String ?? blocks.lazy.compactMap { $0["text"] as? String }.first
    }
}
