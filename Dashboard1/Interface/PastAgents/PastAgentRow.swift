import SwiftUI

/// One past agent with its details, when open. Clicking anywhere on it opens or closes it.
struct PastAgentRow: View {
    let session: PastSession
    @Binding var opened: String?

    private var isOpen: Bool { opened == session.id }

    var body: some View {
        Button { opened.toggle(session.id) } label: {
            VStack(alignment: .leading, spacing: 3) {
                Text(session.title).bodyStyle(size: 12).lineLimit(isOpen ? 4 : 1)
                facts
                if isOpen { details }
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background(isOpen ? Palette.raised : .clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(isOpen ? "Expanded" : "Collapsed")
    }

    private var facts: some View {
        HStack(spacing: 4) {
            Text(session.lastActive, format: .relative(presentation: .named))
            if !session.subagents.isEmpty {
                Text("· \(CountedNoun.subagent.phrase(for: session.subagents.count))")
            }
            Spacer()
            Text("\(compactNumber(session.outputTokens)) tokens")
        }
        .captionStyle(size: 10.5)
    }

    private var details: some View {
        Group {
            DetailField(title: "Last asked", text: session.lastPrompt, lines: 8)
            DetailField(title: "Subagents", text: subagentNames)
        }
        .padding(.top, 4)
    }

    /// One name per line, or nil when there were none.
    private var subagentNames: String? {
        session.subagents.isEmpty ? nil : session.subagents.joined(separator: "\n")
    }
}
