import Foundation

/// Where Claude Code keeps its local files. The app only ever reads them.
/// Their formats are internal to Claude Code, so readers treat every field as optional.
nonisolated struct ClaudeFolder: Sendable {
    private let root = FileManager.default.homeDirectoryForCurrentUser.appending(path: ".claude")

    /// One small JSON file per running Claude Code process.
    var sessions: URL { root.appending(path: "sessions") }
    /// The state of agents that run in the background.
    var jobs: URL { root.appending(path: "jobs") }
    /// Transcripts: <project>/<session>.jsonl, and <project>/<session>/subagents/<agent>.jsonl.
    var projects: URL { root.appending(path: "projects") }

    func jobState(_ jobID: String) -> URL {
        jobs.appending(path: "\(jobID)/state.json")
    }

    static func subagents(ofTranscript transcript: URL) -> URL {
        transcript.deletingPathExtension().appending(path: "subagents")
    }

    /// Each subagent transcript has a small description beside it.
    static func description(ofSubagent transcript: URL) -> URL {
        transcript.deletingPathExtension().appendingPathExtension("meta.json")
    }
}
