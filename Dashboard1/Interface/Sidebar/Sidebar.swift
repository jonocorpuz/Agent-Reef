import SwiftUI

/// The tabs, with the chosen panel scrolling below them.
struct Sidebar: View {
    let agents: [Agent]
    /// Where the history comes from.
    let store: DashboardStore
    @Binding var tab: SidebarTab
    @Binding var selection: String?

    /// How much of the window's right side the sidebar takes up.
    static let coveredWidth = panelWidth + 2 * padding
    private static let panelWidth: CGFloat = 380
    private static let padding: CGFloat = 16

    var body: some View {
        VStack(spacing: 10) {
            TabBar(selection: $tab)
            ScrollViewReader { proxy in
                ScrollView { panel }
                    .scrollIndicators(.never)
                    .onChange(of: selection) { _, id in
                        guard let id else { return }
                        // Wait until the panel has been laid out with the selected row open.
                        Task { proxy.scrollTo(id) }
                    }
            }
        }
        .onExitCommand { selection = nil }
        .frame(width: Self.panelWidth)
        .padding(Self.padding)
    }

    @ViewBuilder private var panel: some View {
        switch tab {
        case .agents:
            AgentsPanel(agents: agents, selection: $selection)
        case .stats where store.hasLoadedHistory:
            StatsPanel(history: store.history)
        case .pastAgents where store.hasLoadedHistory:
            PastAgentsPanel(sessions: store.pastSessions(besides: agents))
        case .stats, .pastAgents:
            EmptyNote(text: "Reading your transcripts…")
        }
    }
}
