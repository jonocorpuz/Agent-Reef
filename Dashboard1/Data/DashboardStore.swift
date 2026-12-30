import Foundation
import Observation

/// Everything the interface shows, kept up to date.
@Observable final class DashboardStore {
    private static let historyInterval: Duration = .seconds(60)

    private(set) var agents: [Agent] = []
    private(set) var history = History()
    private(set) var hasLoadedHistory = false

    /// Whether the stats or past agents are on screen. The history is only read while they are.
    var isHistoryVisible = false {
        didSet { if isHistoryVisible != oldValue { followHistoryIfVisible() } }
    }

    @ObservationIgnored private let liveReader = LiveAgentReader()
    @ObservationIgnored private let liveChanges = LiveChangeMonitor()
    // A separate actor, so a long history scan never holds up live status.
    @ObservationIgnored private let historyReader = HistoryReader()
    @ObservationIgnored private var historyTask: Task<Void, Never>?

    init() { followLiveAgents() }

    /// Every session except those of the given agents, newest first.
    func pastSessions(besides agents: [Agent]) -> [PastSession] {
        let active = Set(agents.map(\.id))
        return history.sessions.filter { !active.contains($0.id) }
    }

    func count(_ status: AgentStatus) -> Int { agents.count { $0.status == status } }

    private func followLiveAgents() {
        Task(priority: .utility) {
            for await _ in liveChanges.changes {
                let latest = await liveReader.snapshot()
                liveChanges.watchForExit(of: latest.processes)
                if latest.agents != agents { agents = latest.agents }
            }
        }
    }

    private func followHistoryIfVisible() {
        historyTask?.cancel()
        guard isHistoryVisible else { return }
        // Low priority, so macOS favors the efficient processor cores.
        historyTask = Task(priority: .utility) {
            while !Task.isCancelled {
                if let latest = await historyReader.history() {
                    if latest != history { history = latest }
                    if !hasLoadedHistory { hasLoadedHistory = true }
                }
                try? await Task.sleep(for: Self.historyInterval, tolerance: Self.historyInterval / 10)
            }
        }
    }
}
