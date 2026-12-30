import SwiftUI

/// Running subagents are always listed. Finished ones wait behind a toggle in the open agent.
struct SubagentList: View {
    let agent: Agent
    let isParentOpen: Bool
    @Binding var selection: String?
    @State private var showsFinished = false

    var body: some View {
        let running = agent.runningSubagents
        let finished = agent.finishedSubagents
        // Keep a subagent on screen if it finishes while you're reading it.
        let beingRead = finished.filter { $0.id == selection }
        let showsToggle = !finished.isEmpty && (isParentOpen || !beingRead.isEmpty)

        if !running.isEmpty || showsToggle {
            VStack(alignment: .leading, spacing: 0) {
                rows(running)
                if showsToggle {
                    finishedToggle(count: finished.count)
                    rows(showsFinished ? finished.reversed() : beingRead)
                }
            }
            .padding(.top, 4)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.black.opacity(0.18))
        }
    }

    private func rows(_ subagents: [Subagent]) -> some View {
        ForEach(subagents) { SubagentRow(subagent: $0, selection: $selection) }
    }

    private func finishedToggle(count: Int) -> some View {
        Button { showsFinished.toggle() } label: {
            Text("\(showsFinished ? "Hide" : "Show") \(count) finished \(CountedNoun.subagent.word(for: count))")
                .font(.mono(11))
                .foregroundStyle(Palette.gold)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityExpanded(showsFinished)
    }
}
