import SwiftUI

/// Every running agent. The selected one shows its details.
struct AgentsPanel: View {
    let agents: [Agent]
    @Binding var selection: String?

    var body: some View {
        VStack(spacing: 8) {
            if agents.isEmpty {
                EmptyNote(text: "The sea is quiet. Start Claude Code in a terminal and your agent will swim in.")
            }
            ForEach(agents) { AgentCard(agent: $0, selection: $selection) }
        }
    }
}
