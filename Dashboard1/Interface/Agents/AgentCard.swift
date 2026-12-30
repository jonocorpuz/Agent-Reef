import SwiftUI

/// One agent with its details, when open, and its subagents.
struct AgentCard: View {
    let agent: Agent
    @Binding var selection: String?

    private var isOpen: Bool { selection == agent.id }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { selection.toggle(agent.id) } label: {
                AgentRow(agent: agent).padding(12)
            }
            .buttonStyle(.plain)
            .accessibilityHint(isOpen ? "Hides details" : "Shows details")

            if isOpen {
                AgentDetails(agent: agent).padding([.horizontal, .bottom], 14)
            }
            SubagentList(agent: agent, isParentOpen: isOpen, selection: $selection)
        }
        .pixelBlock(isOpen ? Palette.raised : Palette.panel)
    }
}
