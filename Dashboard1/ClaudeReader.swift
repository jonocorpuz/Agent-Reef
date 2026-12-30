import Foundation

/// Reads Claude Code's local files in ~/.claude. Strictly read-only.
/// These file formats are internal to Claude Code, so every field is optional here.
actor ClaudeReader {
    private let root = FileManager.default.homeDirectoryForCurrentUser.appending(path: ".claude")
    private var projects: URL { root.appending(path: "projects") }

    // MARK: Live agents

    private var transcriptPaths: [String: URL] = [:]
    private var activityCache: [URL: (offset: Int, activity: AgentActivity)] = [:]

    func liveAgents() -> [Agent] {
        let files = contents(of: root.appending(path: "sessions")).filter { $0.pathExtension == "json" }
        let agents = files.compactMap { file -> Agent? in
            guard let info = json(at: file),
                  let id = info["sessionId"] as? String,
                  let pid = info["pid"] as? Int,
                  isRunning(pid, since: info["startedAt"] as? Double)
            else { return nil }

            let job = (info["jobId"] as? String).flatMap {
                json(at: root.appending(path: "jobs/\($0)/state.json"))
            }
            guard let status = status(info["status"] as? String, job: job?["state"] as? String) else { return nil }
            let folder = info["cwd"] as? String ?? NSHomeDirectory()
            let startedAt = Date(timeIntervalSince1970: (info["startedAt"] as? Double ?? 0) / 1000)
            return Agent(
                id: id,
                name: info["name"] as? String ?? projectName(folder),
                folder: folder,
                isBackground: info["kind"] as? String == "bg",
                status: status,
                waitingFor: info["waitingFor"] as? String,
                startedAt: startedAt,
                activity: transcript(for: id).map { activity(in: $0) } ?? AgentActivity(),
                subagents: subagents(of: id, since: startedAt)
            )
        }
        // One session can be open in two processes. Keep the more urgent one.
        var seen: Set<String> = []
        return agents
            .sorted { ($0.status.rawValue, $1.startedAt) < ($1.status.rawValue, $0.startedAt) }
            .filter { seen.insert($0.id).inserted }
    }

    /// Process ids get reused, so the process must also have started before its session did.
    private func isRunning(_ pid: Int, since startedAt: Double?) -> Bool {
        guard let pid = pid_t(exactly: pid), pid > 0 else { return false }
        var info = kinfo_proc()
        var size = MemoryLayout<kinfo_proc>.stride
        var query = [CTL_KERN, KERN_PROC, KERN_PROC_PID, pid]
        guard sysctl(&query, 4, &info, &size, nil, 0) == 0, size > 0 else { return false }
        guard let startedAt else { return true }
        return Double(info.kp_proc.p_starttime.tv_sec) <= startedAt / 1000 + 5
    }

    /// Returns nil for a finished background agent, which belongs with past agents.
    private func status(_ status: String?, job: String?) -> AgentStatus? {
        switch status {
        case "waiting": return .waiting
        case "busy", "shell": return .working   // "shell": a background command is still running
        default: break
        }
        switch job {
        case "blocked": return .waiting
        case "done", "failed", "stopped": return nil
        default: return .idle
        }
    }

    /// Reads only what was added since last time and keeps older values the new lines don't replace.
    private func activity(in url: URL, isSubagent: Bool = false) -> AgentActivity {
        guard let size = attributes(url)?.size else { return AgentActivity() }
        var known = activityCache[url] ?? (0, AgentActivity())
        if size < known.offset { known = (0, AgentActivity()) }
        guard size > known.offset,
              let data = try? Data(contentsOf: url, options: .mappedIfSafe),
              let end = data.lastIndex(of: 0x0A).map({ $0 + 1 }), end > known.offset
        else { return known.activity }

        var result = AgentActivity()
        result.endedTurn = known.activity.endedTurn   // the new lines may hold no turn at all
        readBack(data[known.offset..<end], into: &result, isSubagent: isSubagent)
        result.action = result.action ?? known.activity.action
        result.message = result.message ?? known.activity.message
        result.prompt = result.prompt ?? known.activity.prompt
        for path in known.activity.files where result.files.count < 5 && !result.files.contains(path) {
            result.files.append(path)
        }
        activityCache[url] = (end, result)
        return result
    }

    // MARK: Subagents

    private struct SubagentInfo { var name: String; var kind: String; var prompt: String?; var startedAt: Date }
    private var subagentInfo: [URL: SubagentInfo] = [:]

    /// Subagents live in <session>/subagents/agent-<id>.jsonl, each with a .meta.json beside it.
    private func subagents(of id: String, since start: Date) -> [Subagent] {
        guard let folder = transcript(for: id)?.deletingPathExtension().appending(path: "subagents") else { return [] }
        return contents(of: folder).filter { $0.pathExtension == "jsonl" }.compactMap { url -> Subagent? in
            guard let modified = attributes(url)?.modified, modified >= start else { return nil }
            let info = subagentInfo(url)
            var activity = activity(in: url, isSubagent: true)
            activity.prompt = info.prompt
            // A subagent that was killed never ends its turn, so long silence also counts as finished.
            let isRunning = !activity.endedTurn && modified.timeIntervalSinceNow > -30 * 60
            return Subagent(
                id: url.deletingPathExtension().lastPathComponent, name: info.name, kind: info.kind,
                isRunning: isRunning, startedAt: info.startedAt, lastActive: modified, activity: activity)
        }
        .sorted { $0.startedAt < $1.startedAt }
    }

    private func subagentInfo(_ url: URL) -> SubagentInfo {
        if let known = subagentInfo[url] { return known }
        let meta = json(at: url.deletingPathExtension().appendingPathExtension("meta.json"))
        var info = SubagentInfo(
            name: meta?["description"] as? String ?? "Subagent", kind: meta?["agentType"] as? String ?? "",
            startedAt: attributes(url)?.created ?? .distantPast)
        // The first user line holds the task and the start time.
        if let data = try? Data(contentsOf: url, options: .mappedIfSafe) {
            for line in data.prefix(8_000_000).split(separator: UInt8(ascii: "\n"), maxSplits: 20) {
                guard let row = parse(line), row["type"] as? String == "user" else { continue }
                let content = (row["message"] as? [String: Any])?["content"]
                info.prompt = content as? String ?? (content as? [[String: Any]])?.lazy.compactMap { $0["text"] as? String }.first
                info.startedAt = (row["timestamp"] as? String).flatMap(timestamp) ?? info.startedAt
                // Remember it only once complete; both files may still be being written.
                if meta != nil { subagentInfo[url] = info }
                break
            }
        }
        return info
    }

    private func transcript(for id: String) -> URL? {
        if let known = transcriptPaths[id] { return known }
        let match = contents(of: projects)
            .map { $0.appending(path: "\(id).jsonl") }
            .first { FileManager.default.fileExists(atPath: $0.path) }
        transcriptPaths[id] = match
        return match
    }

    /// Newest line first, until everything is known and at least 512 KB has been covered.
    private func readBack(_ data: Data, into result: inout AgentActivity, isSubagent: Bool) {
        let markers = ["assistant", "user", "last-prompt"].map { Data(#""type":"\#($0)""#.utf8) }
        var isNewest = true
        var end = data.endIndex
        while end > data.startIndex,
              data.endIndex - end < 512_000 || result.action == nil || result.message == nil
                || (result.prompt == nil && !isSubagent) {
            let start = data[..<(end - 1)].lastIndex(of: 0x0A).map { $0 + 1 } ?? data.startIndex
            let line = data[start..<end]
            end = start
            guard markers.contains(where: { line.range(of: $0) != nil }), let row = parse(line) else { continue }
            if isNewest, let type = row["type"] as? String, type == "user" || type == "assistant" {
                isNewest = false
                result.endedTurn = endsTurn(row)
            }
            switch row["type"] as? String {
            case "last-prompt":
                if result.prompt == nil { result.prompt = row["lastPrompt"] as? String }
            case "assistant":
                guard isSubagent || row["isSidechain"] as? Bool != true,
                      let message = row["message"] as? [String: Any],
                      let blocks = message["content"] as? [[String: Any]] else { continue }
                for block in blocks.reversed() {
                    if let text = block["text"] as? String, !text.isEmpty, result.message == nil {
                        result.message = text
                    }
                    guard block["type"] as? String == "tool_use",
                          let name = block["name"] as? String else { continue }
                    let input = block["input"] as? [String: Any] ?? [:]
                    if result.action == nil { result.action = describe(name, input) }
                    // Subagents deliver their report through this tool rather than as a message.
                    if name == "SubagentHandback", result.message == nil { result.message = input["message"] as? String }
                    if ["Edit", "Write", "NotebookEdit"].contains(name),
                       let path = (input["file_path"] ?? input["notebook_path"]) as? String,
                       !result.files.contains(path), result.files.count < 5 {
                        result.files.append(path)
                    }
                }
            default: break
            }
        }
    }

    private func endsTurn(_ row: [String: Any]) -> Bool {
        if row["toolEndsTurn"] as? Bool == true { return true }   // handed its report back
        let message = row["message"] as? [String: Any]
        if row["type"] as? String == "assistant" { return message?["stop_reason"] as? String == "end_turn" }
        let blocks = message?["content"] as? [[String: Any]] ?? []
        return blocks.contains { ($0["text"] as? String)?.hasPrefix("[Request interrupted") == true }
    }

    private func describe(_ tool: String, _ input: [String: Any]) -> String {
        let file = (input["file_path"] as? String).map { ($0 as NSString).lastPathComponent }
        switch tool {
        case "Bash": return input["description"] as? String ?? "Running a command"
        case "Read": return "Reading \(file ?? "a file")"
        case "Edit", "Write": return "Editing \(file ?? "a file")"
        case "Agent", "Task": return "Subagent: \(input["description"] as? String ?? "working")"
        case "WebSearch": return "Searching: \(input["query"] as? String ?? "the web")"
        case "SubagentHandback": return "Reported back"
        case "AskUserQuestion": return "Asking you a question"
        default:
            // mcp__server__tool_name -> "tool name"
            let short = tool.components(separatedBy: "__").last ?? tool
            return "Using \(short.replacingOccurrences(of: "_", with: " "))"
        }
    }

    // MARK: History

    private struct Reply { var time: Date; var model: String; var outputTokens: Int }

    /// Everything learned from one transcript so far. Transcripts only grow,
    /// so later scans continue from `offset`.
    private struct Digest {
        var offset = 0
        var folder: String?
        var title: String?
        var lastPrompt: String?
        var replies: [String: Reply] = [:]
    }

    private var digests: [URL: Digest] = [:]

    func history() -> History {
        guard let walker = FileManager.default.enumerator(at: projects, includingPropertiesForKeys: nil) else {
            return History()
        }
        var files: Set<URL> = []
        for case let url as URL in walker where url.pathExtension == "jsonl" {
            files.insert(url)
            autoreleasepool { scan(url) }
        }
        digests = digests.filter { files.contains($0.key) }
        return summarize()
    }

    private func scan(_ url: URL) {
        var digest = digests[url] ?? Digest()
        guard let size = attributes(url)?.size, size != digest.offset else { return }
        if size < digest.offset { digest = Digest() }
        guard let data = try? Data(contentsOf: url, options: .mappedIfSafe) else { return }

        let userMarker = Array(#""type":"user""#.utf8)
        let markers = [#""type":"assistant""#, #""type":"ai-title""#, #""type":"agent-name""#, #""type":"last-prompt""#]
            .map { Array($0.utf8) }

        data.withUnsafeBytes { (buffer: UnsafeRawBufferPointer) in
            guard let base = buffer.baseAddress else { return }
            var start = digest.offset
            while start < buffer.count,
                  let newline = memchr(base + start, 0x0A, buffer.count - start) {
                let length = base.distance(to: UnsafeRawPointer(newline)) - start
                let line = base + start
                // Parsing JSON is the slow part, so skip lines that can't matter.
                // The first user line says where the session started; agents may change folder later.
                if markers.contains(where: { memmem(line, length, $0, $0.count) != nil })
                    || (digest.folder == nil && memmem(line, length, userMarker, userMarker.count) != nil) {
                    autoreleasepool {
                        if let row = parse(Data(bytes: line, count: length)) { absorb(row, into: &digest) }
                    }
                }
                start += length + 1
            }
            digest.offset = start
        }
        digests[url] = digest
    }

    private func absorb(_ row: [String: Any], into digest: inout Digest) {
        switch row["type"] as? String {
        case "ai-title": digest.title = row["aiTitle"] as? String ?? digest.title
        case "agent-name": digest.title = row["agentName"] as? String ?? digest.title
        case "last-prompt": digest.lastPrompt = row["lastPrompt"] as? String ?? digest.lastPrompt
        case "user":
            if digest.folder == nil { digest.folder = row["cwd"] as? String }
        case "assistant":
            guard let message = row["message"] as? [String: Any],
                  let id = message["id"] as? String,
                  let model = message["model"] as? String, model != "<synthetic>",
                  let time = (row["timestamp"] as? String).flatMap(timestamp) else { return }
            if digest.folder == nil { digest.folder = row["cwd"] as? String }
            // One reply spans several lines with the same id. The largest count is the final one.
            let tokens = (message["usage"] as? [String: Any])?["output_tokens"] as? Int ?? 0
            let previous = digest.replies[id]?.outputTokens ?? 0
            digest.replies[id] = Reply(time: time, model: model, outputTokens: max(tokens, previous))
        default: break
        }
    }

    private func summarize() -> History {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        // Some time zones skip midnight when clocks change, so always return to the start of the day.
        func daysBefore(_ day: Date, _ count: Int) -> Date {
            calendar.startOfDay(for: calendar.date(byAdding: .day, value: -count, to: day)!)
        }
        let window = (0..<14).reversed().map { daysBefore(today, $0) }

        var sessions: [String: PastSession] = [:]
        var days = Dictionary(uniqueKeysWithValues: window.map { ($0, DayUsage(day: $0)) })
        var sessionsByDay: [Date: Set<String>] = [:]
        var models: [String: Int] = [:]
        var activeDays: Set<Date> = []
        var subagentURLs: [String: [(url: URL, last: Date)]] = [:]
        var counted: Set<String> = []   // resumed sessions copy earlier replies into a new file

        // Forked sessions repeat replies from the original. The fullest transcript owns them,
        // and a session that owns nothing is just a copy.
        var owners: Set<String> = []
        let ordered = digests.filter { !$0.value.replies.isEmpty }
            .sorted { ($1.value.replies.count, $0.key.path) < ($0.value.replies.count, $1.key.path) }
        for (url, digest) in ordered {
            // projects/<project>/<session>.jsonl, or .../<session>/subagents/<agent>.jsonl
            let parts = url.pathComponents
            let nested = parts.lastIndex(of: "subagents")
            let isMain = nested == nil
            let id = nested.map { parts[$0 - 1] } ?? url.deletingPathExtension().lastPathComponent

            if !isMain { subagentURLs[id, default: []].append((url, digest.replies.values.map(\.time).max() ?? .distantPast)) }

            var session = sessions[id] ?? PastSession(
                id: id, title: "", folder: digest.folder ?? "", lastActive: .distantPast, outputTokens: 0)
            if isMain {
                session.title = digest.title ?? digest.lastPrompt ?? ""
                session.folder = digest.folder ?? session.folder
                session.lastPrompt = digest.lastPrompt
            }
            for (replyID, reply) in digest.replies {
                session.lastActive = max(session.lastActive, reply.time)
                guard counted.insert(replyID).inserted else { continue }
                owners.insert(id)
                session.outputTokens += reply.outputTokens

                let day = calendar.startOfDay(for: reply.time)
                activeDays.insert(day)
                guard days[day] != nil else { continue }
                days[day]?.outputTokens += reply.outputTokens
                days[day]?.replies += 1
                sessionsByDay[day, default: []].insert(id)
                models[reply.model, default: 0] += reply.outputTokens
            }
            sessions[id] = session
        }
        for (id, found) in subagentURLs {
            sessions[id]?.subagents = found.sorted { $0.last < $1.last }.map { subagentInfo($0.url).name }
        }
        for (day, ids) in sessionsByDay { days[day]?.sessions = ids.count }

        // A streak survives until a full day is missed, so it may end yesterday.
        var streak = 0
        var cursor = activeDays.contains(today) ? today : daysBefore(today, 1)
        while activeDays.contains(cursor) {
            streak += 1
            cursor = daysBefore(cursor, 1)
        }

        return History(
            sessions: sessions.values.filter { owners.contains($0.id) }.map {
                var session = $0
                if session.title.isEmpty { session.title = "Untitled session" }
                return session
            }.sorted { $0.lastActive > $1.lastActive },
            days: window.compactMap { days[$0] },
            models: models.map { ModelUsage(model: $0.key, outputTokens: $0.value) }
                .sorted { $0.outputTokens > $1.outputTokens },
            streak: streak
        )
    }

    // MARK: Files

    private func contents(of folder: URL) -> [URL] {
        (try? FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)) ?? []
    }

    private func attributes(_ url: URL) -> (size: Int, modified: Date, created: Date)? {
        guard let info = try? FileManager.default.attributesOfItem(atPath: url.path),
              let size = info[.size] as? Int, let modified = info[.modificationDate] as? Date else { return nil }
        return (size, modified, info[.creationDate] as? Date ?? modified)
    }

    private var lastGoodJSON: [URL: [String: Any]] = [:]

    /// Claude Code rewrites these small files in place, so a read can catch one half-written.
    /// The previous version stands in until the next poll.
    private func json(at url: URL) -> [String: Any]? {
        guard let data = try? Data(contentsOf: url) else { lastGoodJSON[url] = nil; return nil }
        if let value = parse(data) { lastGoodJSON[url] = value }
        return lastGoodJSON[url]
    }

    private func parse(_ data: Data) -> [String: Any]? {
        try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    }

    private func timestamp(_ text: String) -> Date? {
        try? Date(text, strategy: Date.ISO8601FormatStyle(includingFractionalSeconds: true))
    }
}
