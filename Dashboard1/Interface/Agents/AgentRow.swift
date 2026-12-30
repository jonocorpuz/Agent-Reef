import SwiftUI

/// An agent at a glance: its creature, name, latest action and status.
struct AgentRow: View {
    let agent: Agent

    /// As wide as the widest creature, so that names line up.
    private static let creatureWidth: CGFloat = 42

    var body: some View {
        HStack(spacing: 12) {
            PixelSpriteView(sprite: CreatureLook.forAgent(agent.id).frames[0])
                .frame(width: Self.creatureWidth)
            VStack(alignment: .leading, spacing: 3) {
                Text(agent.name).font(.name).foregroundStyle(Palette.cream)
                Text(agent.summary).captionStyle()
                statusLine
            }
            .lineLimit(1)
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
    }

    private var statusLine: some View {
        HStack(spacing: 10) {
            StatusTag(status: agent.status)
            let helpers = agent.runningSubagents.count
            if helpers > 0 {
                Text("+ \(CountedNoun.subagent.phrase(for: helpers))").bodyStyle()
            }
        }
    }
}
