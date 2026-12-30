import SwiftUI

/// One subagent with its details, when open.
struct SubagentRow: View {
    let subagent: Subagent
    @Binding var selection: String?

    private var isOpen: Bool { selection == subagent.id }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button { selection.toggle(subagent.id) } label: { label }
                .buttonStyle(.plain)
                .accessibilityExpanded(isOpen)
            if isOpen {
                SubagentDetails(subagent: subagent).padding(.leading, 24)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 5)
    }

    private var label: some View {
        HStack(spacing: 10) {
            PixelSpriteView(sprite: CreatureLook.forSubagent(subagent.id).frames[0])
                .opacity(subagent.isRunning ? 1 : 0.45)
            VStack(alignment: .leading, spacing: 1) {
                Text(subagent.name).bodyStyle(size: 12)
                Text(progress).captionStyle(size: 10.5)
            }
            .lineLimit(1)
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
    }

    private var progress: String {
        subagent.isRunning ? subagent.activity.action ?? "Starting" : "Finished"
    }
}
