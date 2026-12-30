import Foundation
import Observation

@Observable final class DashboardStore {
    private(set) var agents: [Agent] = []
    private(set) var history = History()
    private(set) var hasLoadedHistory = false

    private let reader = LiveAgentReader()
    // Separate so the first, slow history scan never holds up live status.
    private let historyReader = HistoryReader()

    init() {
        Task {
            while true {
                let latest = await reader.snapshot().agents
                if latest != agents { agents = latest }
                try? await Task.sleep(for: .seconds(2))
            }
        }
        Task {
            while true {
                guard let latest = await historyReader.history() else { return }
                if latest != history { history = latest }
                hasLoadedHistory = true
                try? await Task.sleep(for: .seconds(60))
            }
        }
    }

    /// Every session that isn't active right now, newest first.
    var pastSessions: [PastSession] {
        let active = Set(agents.map(\.id))
        return history.sessions.filter { !active.contains($0.id) }
    }

    func count(_ status: AgentStatus) -> Int { agents.count { $0.status == status } }
}
