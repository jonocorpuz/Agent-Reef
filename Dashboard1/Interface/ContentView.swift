import SwiftUI

/// The main window: the reef fills it, with the header and the sidebar on top.
struct ContentView: View {
    let store: DashboardStore
    @AppStorage("tab") private var tab = SidebarTab.agents
    /// The id of the agent or subagent showing its details.
    @State private var selection: String?
    @State private var isWindowVisible = true
    @State private var agentsWhenHidden: [Agent] = []

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ReefView(
                agents: agents, coveredWidth: Sidebar.coveredWidth, selection: selection,
                isVisible: isWindowVisible, onSelect: open)
                .accessibilityHidden(true)   // The agent list offers the same information and actions.
            ReefHeader(agents: agents)
                .frame(maxWidth: .infinity, alignment: .leading)
                .allowsHitTesting(false)
            Sidebar(agents: agents, store: store, tab: $tab, selection: $selection)
        }
        .ignoresSafeArea()
        .frame(minWidth: 900, minHeight: 600)
        .preferredColorScheme(.dark)
        .onWindowVisibilityChange { isVisible in
            agentsWhenHidden = isVisible ? [] : store.agents
            isWindowVisible = isVisible
        }
        .onChange(of: showsHistory, initial: true) { store.isHistoryVisible = showsHistory }
    }

    /// A hidden window keeps the agents it last showed. Because it then doesn't read them from the
    /// store, SwiftUI doesn't update and lay out the whole window for changes nobody can see.
    private var agents: [Agent] { isWindowVisible ? store.agents : agentsWhenHidden }

    /// Reading the history takes work, so it's only done while a panel shows it.
    private var showsHistory: Bool { isWindowVisible && tab.showsHistory }

    private func open(_ id: String) {
        selection = id
        tab = .agents
    }
}
