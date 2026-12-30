import Foundation

/// What an agent is up to. Decides how deep its creature swims.
nonisolated enum AgentStatus: Int, Sendable, CaseIterable {
    case waiting, working, idle

    var label: String {
        switch self {
        case .waiting: "Needs you"
        case .working: "Working"
        case .idle: "Idle"
        }
    }
}

/// The latest things an agent did, read from the end of its transcript.
nonisolated struct AgentActivity: Sendable, Equatable {
    var action: String?
    var message: String?
    var prompt: String?
    var files: [String] = []
    /// The transcript ends with a completed turn, so nothing more is coming unless it's resumed.
    var endedTurn = false
}

/// A helper started by an agent.
nonisolated struct Subagent: Identifiable, Sendable, Equatable {
    let id: String
    var name: String
    var kind: String
    var isRunning: Bool
    var startedAt: Date
    var lastActive: Date
    var activity = AgentActivity()
}

nonisolated struct Agent: Identifiable, Sendable, Equatable {
    let id: String
    var name: String
    var folder: String
    var isBackground: Bool
    var status: AgentStatus
    var waitingFor: String?
    var startedAt: Date
    var activity = AgentActivity()
    /// Oldest first, only those started since this session was opened.
    var subagents: [Subagent] = []

    var runningSubagents: [Subagent] { subagents.filter(\.isRunning) }
    var finishedSubagents: [Subagent] { subagents.filter { !$0.isRunning } }

    var project: String { projectName(folder) }
}

nonisolated struct PastSession: Identifiable, Sendable, Equatable {
    let id: String
    var title: String
    var folder: String
    var lastActive: Date
    var outputTokens: Int
    var lastPrompt: String?
    /// What each subagent was asked to do, in the order they last replied.
    var subagents: [String] = []

    var project: String { projectName(folder) }
}

nonisolated struct DayUsage: Identifiable, Sendable, Equatable {
    let day: Date
    var outputTokens = 0
    var replies = 0
    var sessions = 0
    var id: Date { day }
}

nonisolated struct ModelUsage: Identifiable, Sendable, Equatable {
    let model: String
    var outputTokens: Int
    var id: String { model }
}

nonisolated struct History: Sendable, Equatable {
    var sessions: [PastSession] = []
    /// How many days the usage numbers go back, today included.
    static let daysShown = 14

    /// The last days, oldest first, including days with no activity.
    var days: [DayUsage] = []
    /// Output tokens by model over those days.
    var models: [ModelUsage] = []
    var streak = 0
}

nonisolated func projectName(_ folder: String) -> String {
    folder == NSHomeDirectory() ? "Home" : (folder as NSString).lastPathComponent
}

nonisolated func compactNumber(_ n: Int) -> String {
    n.formatted(.number.notation(.compactName).precision(.significantDigits(1...3)))
}

/// "claude-opus-5-6" -> "Opus 5.6"
nonisolated func modelName(_ id: String) -> String {
    let parts = id.split(separator: "-").filter { $0 != "claude" && $0.count < 8 }
    let words = parts.filter { Int($0) == nil }.map { $0.capitalized }
    let version = parts.filter { Int($0) != nil }.joined(separator: ".")
    return (words + [version]).joined(separator: " ").trimmingCharacters(in: .whitespaces)
}
