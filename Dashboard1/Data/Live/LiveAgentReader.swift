import Foundation

/// What is running at one moment.
nonisolated struct LiveSnapshot: Sendable {
    var agents: [Agent] = []
    var processes: Set<pid_t> = []
}

/// Finds the Claude Code sessions that are open right now and what each one is doing.
actor LiveAgentReader {
    /// A session file whose process is still running.
    private struct Session {
        let id: String
        let process: pid_t
        let startedAt: Date
        let details: JSONObject
    }

    private let folder = ClaudeFolder()
    private var stateFiles = JSONFileReader()
    private var activities = ActivityReader()
    private var subagents = SubagentReader()
    private var transcripts: [String: URL] = [:]

    func snapshot() -> LiveSnapshot {
        let sessions = FileManager.default.files(in: folder.sessions, withExtension: "json").compactMap(session)
        return LiveSnapshot(
            agents: Self.mostUrgentPerSession(sessions.compactMap(agent)),
            processes: Set(sessions.map(\.process)))
    }

    private func session(at url: URL) -> Session? {
        guard let details = stateFiles.read(url),
              let id = details["sessionId"] as? String,
              let process = (details["pid"] as? Int).flatMap(pid_t.init(exactly:)) else { return nil }
        let startedAt = (details["startedAt"] as? Double).map { $0 / 1000 }   // stored in milliseconds
        guard RunningProcess.exists(process, sessionStartedAt: startedAt) else { return nil }
        return Session(
            id: id, process: process, startedAt: Date(timeIntervalSince1970: startedAt ?? 0), details: details)
    }

    private func agent(for session: Session) -> Agent? {
        guard let status = status(of: session) else { return nil }
        let details = session.details
        let workingFolder = details["cwd"] as? String ?? NSHomeDirectory()
        let transcript = transcript(of: session.id)
        return Agent(
            id: session.id,
            name: details["name"] as? String ?? projectName(workingFolder),
            folder: workingFolder,
            isBackground: details["kind"] as? String == "bg",
            status: status,
            waitingFor: details["waitingFor"] as? String,
            startedAt: session.startedAt,
            activity: transcript.map { activities.activity(in: $0) } ?? AgentActivity(),
            subagents: transcript.map { subagents.subagents(ofTranscript: $0, since: session.startedAt) } ?? [])
    }

    /// Returns nil for a finished background agent, which belongs with past agents.
    private func status(of session: Session) -> AgentStatus? {
        let job = (session.details["jobId"] as? String).flatMap { stateFiles.read(folder.jobState($0)) }
        switch session.details["status"] as? String {
        case "waiting": return .waiting
        case "busy", "shell": return .working   // "shell": a background command is still running
        default: break
        }
        switch job?["state"] as? String {
        case "blocked": return .waiting
        case "done", "failed", "stopped": return nil
        default: return .idle
        }
    }

    /// A session's transcript never moves, so it is looked for only until it's found.
    private func transcript(of sessionID: String) -> URL? {
        if let known = transcripts[sessionID] { return known }
        let projects = try? FileManager.default.contentsOfDirectory(at: folder.projects, includingPropertiesForKeys: nil)
        let match = projects?
            .map { $0.appending(path: "\(sessionID).jsonl") }
            .first { FileManager.default.fileExists(atPath: $0.path) }
        transcripts[sessionID] = match
        return match
    }

    /// One session can be open in two processes. Keeps the more urgent one.
    private static func mostUrgentPerSession(_ agents: [Agent]) -> [Agent] {
        var seen: Set<String> = []
        return agents
            .sorted { ($0.status.rawValue, $1.startedAt) < ($1.status.rawValue, $0.startedAt) }
            .filter { seen.insert($0.id).inserted }
    }
}
