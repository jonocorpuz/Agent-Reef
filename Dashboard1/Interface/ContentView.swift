import SwiftUI

/// The main window: the reef fills it, with the header and the sidebar on top.
struct ContentView: View {
    let store: DashboardStore
    @AppStorage("tab") private var tab = SidebarTab.agents
    /// The id of the agent or subagent showing its details.
    @State private var selection: String?

    var body: some View {
        ZStack(alignment: .topTrailing) {
            ReefView(agents: store.agents, coveredWidth: Sidebar.coveredWidth, selection: selection, onSelect: open)
                .accessibilityHidden(true)   // The agent list offers the same information and actions.
            ReefHeader(store: store)
                .frame(maxWidth: .infinity, alignment: .leading)
                .allowsHitTesting(false)
            Sidebar(store: store, tab: $tab, selection: $selection)
        }
        .ignoresSafeArea()
        .frame(minWidth: 900, minHeight: 600)
        .preferredColorScheme(.dark)
        // Reading the history takes work, so it's only done while a panel shows it.
        .onAppear { store.isHistoryVisible = tab.showsHistory }
        .onChange(of: tab) { store.isHistoryVisible = tab.showsHistory }
        .onDisappear { store.isHistoryVisible = false }
    }

    private func open(_ id: String) {
        selection = id
        tab = .agents
    }
}
