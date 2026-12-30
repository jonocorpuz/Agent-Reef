import SwiftUI

struct ContentView: View {
    enum Tab: String, CaseIterable { case agents = "Agents", stats = "Stats", past = "Past agents" }

    let store: DashboardStore
    @AppStorage("tab") private var tab = Tab.agents
    @AppStorage("selection") private var selection: String?

    private let panelWidth: CGFloat = 380

    var body: some View {
        ZStack(alignment: .topTrailing) {
            OceanScene(agents: store.agents, coveredWidth: panelWidth + 32, selection: Binding(
                get: { selection },
                set: { selection = $0; tab = .agents }))
            header.frame(maxWidth: .infinity, alignment: .leading).padding(20).allowsHitTesting(false)
            sidebar
        }
        .ignoresSafeArea()
        .frame(minWidth: 900, minHeight: 600)
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Claude Reef").font(.pixel(46)).foregroundStyle(Palette.cream)
                .shadow(color: Palette.ink, radius: 0, x: 3, y: 4)
            HStack(spacing: 14) {
                ForEach(AgentStatus.allCases, id: \.self) { status in
                    let count = store.count(status)
                    if count > 0 {
                        HStack(spacing: 6) {
                            Rectangle().fill(Palette.status(status)).frame(width: 8, height: 8)
                            Text("\(count)").font(.digits(13)).foregroundStyle(Palette.cream)
                            Text(status == .waiting && count > 1 ? "need you" : status.label.lowercased()).font(.pixel(14)).foregroundStyle(Palette.cream)
                        }
                    }
                }
                let helpers = store.agents.reduce(0) { $0 + $1.runningSubagents.count }
                if helpers > 0 {
                    HStack(spacing: 6) {
                        Text("+ \(helpers)").font(.digits(13))
                        Text(helpers == 1 ? "subagent" : "subagents").font(.pixel(14))
                    }
                    .foregroundStyle(Palette.cream)
                }
                if store.agents.isEmpty { Text("No agents running").font(.pixel(14)).foregroundStyle(Palette.cream) }
            }
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(Palette.ink.opacity(0.8))
        }
        .padding(.top, 16)
    }

    private var sidebar: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                ForEach(Array(Tab.allCases.enumerated()), id: \.element) { index, item in
                    Button { tab = item } label: { Text(item.rawValue).frame(maxWidth: .infinity) }
                        .buttonStyle(PixelButtonStyle(
                            fill: tab == item ? Palette.cream : Palette.panel,
                            text: tab == item ? Palette.ink : Palette.cream))
                        .keyboardShortcut(KeyEquivalent(Character("\(index + 1)")), modifiers: .command)
                        .accessibilityAddTraits(tab == item ? .isSelected : [])
                }
            }
            ScrollViewReader { proxy in
            ScrollView {
                switch tab {
                case .agents: AgentsPanel(agents: store.agents, selection: $selection)
                case .stats where store.hasLoadedHistory: StatsPanel(history: store.history)
                case .past where store.hasLoadedHistory: PastAgentsPanel(sessions: store.pastSessions)
                default: EmptyNote(text: "Reading your transcripts…")
                }
            }
            .scrollIndicators(.never)
            .onChange(of: selection) { _, id in
                guard let id else { return }
                Task { proxy.scrollTo(id) }
            }
            }
        }
        .onExitCommand { selection = nil }
        .frame(width: panelWidth)
        .padding(16)
    }
}
