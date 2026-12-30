import Foundation

/// Reads Claude Code's local files in ~/.claude. Strictly read-only.
/// These file formats are internal to Claude Code, so every field is optional here.
actor ClaudeReader {
    private let root = FileManager.default.homeDirectoryForCurrentUser.appending(path: ".claude")
    private var projects: URL { root.appending(path: "projects") }

    // MARK: Live agents

    private var transcriptPaths: [String: URL] = [:]
    private var activityCache: [URL: (modified: Date, activity: AgentActivity)] = [:]

    func liveAgents() -> [Agent] {
        let files = contents(of: root.appending(path: "sessions")).filter { $0.pathExtension == "json" }
        let agents = files.compactMap { file -> Agent? in
            guard let info = json(at: file),
                  let id = info["sessionId"] as? String,
                  let pid = info["pid"] as? Int,
                  kill(pid_t(pid), 0) == 0 || errno == EPERM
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
        return agents.sorted {
            ($0.status.rawValue, $1.startedAt) < ($1.status.rawValue, $0.startedAt)
        }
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

    private func activity(in url: URL, isSubagent: Bool = false) -> AgentActivity {
        guard let modified = attributes(url)?.modified else { return AgentActivity() }
        if let cached = activityCache[url], cached.modified == modified { return cached.activity }
        // Lines can be large, so look further back only if the recent end has no reply in it.
        var result = AgentActivity()
        for size: UInt64 in [512_000, 6_000_000] {
            result = readTail(url, bytes: size, isSubagent: isSubagent)
            if result.action != nil || result.message != nil { break }
        }
        activityCache[url] = (modified, result)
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
            name: meta?["description"] as? String ?? "Subagent", kind: meta?["agentType"] as? String ?? "", startedAt: .now)
        // The first user line holds the task and the start time.
        if let handle = try? FileHandle(forReadingFrom: url) {
            defer { try? handle.close() }
            let head = (try? handle.read(upToCount: 256_000)) ?? Data()
            for line in head.split(separator: UInt8(ascii: "\n")) {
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

    private func readTail(_ url: URL, bytes: UInt64, isSubagent: Bool) -> AgentActivity {
        var result = AgentActivity()
        guard let handle = try? FileHandle(forReadingFrom: url) else { return result }
        defer { try? handle.close() }
        guard let end = try? handle.seekToEnd() else { return result }
        try? handle.seek(toOffset: end > bytes ? end - bytes : 0)
        guard let data = try? handle.readToEnd() else { return result }

        var isNewest = true
        for range in lineRanges(data).reversed() {
            guard let row = parse(data.subdata(in: range)) else { continue }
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
                    if ["Edit", "Write", "NotebookEdit"].contains(name),
                       let path = (input["file_path"] ?? input["notebook_path"]) as? String,
                       !result.files.contains(path), result.files.count < 5 {
                        result.files.append(path)
                    }
                }
            default: break
            }
        }
        return result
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
        let window = (0..<14).reversed().compactMap { calendar.date(byAdding: .day, value: -$0, to: today) }

        var sessions: [String: PastSession] = [:]
        var days = Dictionary(uniqueKeysWithValues: window.map { ($0, DayUsage(day: $0)) })
        var sessionsByDay: [Date: Set<String>] = [:]
        var models: [String: Int] = [:]
        var activeDays: Set<Date> = []
        var subagentURLs: [String: [(url: URL, last: Date)]] = [:]
        var counted: Set<String> = []   // resumed sessions copy earlier replies into a new file

        for (url, digest) in digests where !digest.replies.isEmpty {
            // projects/<project>/<session>.jsonl, or .../<session>/subagents/<agent>.jsonl
            let parts = url.pathComponents.dropFirst(projects.pathComponents.count + 1)
            guard let first = parts.first else { continue }
            let id = first.replacingOccurrences(of: ".jsonl", with: "")
            let isMain = parts.count == 1

            if parts.count > 1 { subagentURLs[id, default: []].append((url, digest.replies.values.map(\.time).max() ?? .distantPast)) }

            var session = sessions[id] ?? PastSession(
                id: id, title: "", folder: digest.folder ?? "", lastActive: .distantPast, outputTokens: 0)
            if isMain {
                session.title = digest.title ?? digest.lastPrompt ?? ""
                session.folder = digest.folder ?? session.folder
                session.lastPrompt = digest.lastPrompt
            }
            for (replyID, reply) in digest.replies {
                session.lastActive = max(session.lastActive, reply.time)
                session.outputTokens += reply.outputTokens

                let day = calendar.startOfDay(for: reply.time)
                activeDays.insert(day)
                guard days[day] != nil, counted.insert(replyID).inserted else { continue }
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
        var cursor = activeDays.contains(today) ? today : calendar.date(byAdding: .day, value: -1, to: today)!
        while activeDays.contains(cursor) {
            streak += 1
            cursor = calendar.date(byAdding: .day, value: -1, to: cursor)!
        }

        return History(
            sessions: sessions.values.map {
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

    /// Much faster than `split` on large data.
    private func lineRanges(_ data: Data) -> [Range<Int>] {
        data.withUnsafeBytes { buffer in
            guard let base = buffer.baseAddress else { return [] }
            var ranges: [Range<Int>] = []
            var start = 0
            while start < buffer.count {
                let found = memchr(base + start, 0x0A, buffer.count - start)
                let end = found.map { base.distance(to: UnsafeRawPointer($0)) } ?? buffer.count
                if end > start { ranges.append(start..<end) }
                start = end + 1
            }
            return ranges
        }
    }

    private func attributes(_ url: URL) -> (size: Int, modified: Date)? {
        guard let info = try? FileManager.default.attributesOfItem(atPath: url.path),
              let size = info[.size] as? Int, let modified = info[.modificationDate] as? Date else { return nil }
        return (size, modified)
    }

    private func json(at url: URL) -> [String: Any]? {
        (try? Data(contentsOf: url)).flatMap(parse)
    }

    private func parse(_ data: Data) -> [String: Any]? {
        try? JSONSerialization.jsonObject(with: data) as? [String: Any]
    }

    private func timestamp(_ text: String) -> Date? {
        try? Date(text, strategy: Date.ISO8601FormatStyle(includingFractionalSeconds: true))
    }
}
