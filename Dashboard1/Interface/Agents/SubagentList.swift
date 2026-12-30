import SwiftUI

/// Running subagents are always listed. Finished ones wait behind a toggle in the open agent.
struct SubagentList: View {
    let agent: Agent
    let isParentOpen: Bool
    @Binding var selection: String?
    @State private var showsFinished = false

    var body: some View {
        let running = agent.runningSubagents, finished = agent.finishedSubagents
        // Keep a subagent on screen if it finishes while you're reading it.
        let reading = finished.filter { $0.id == selection }
        let showsToggle = isParentOpen || !reading.isEmpty
        if !running.isEmpty || (showsToggle && !finished.isEmpty) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(running) { row($0) }
                if showsToggle, !finished.isEmpty {
                    Button { showsFinished.toggle() } label: {
                        Text("\(showsFinished ? "Hide" : "Show") \(finished.count) finished subagent\(finished.count == 1 ? "" : "s")")
                            .font(.mono(11)).foregroundStyle(Palette.gold)
                            .padding(.horizontal, 14).padding(.vertical, 7)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    ForEach(showsFinished ? finished.reversed() : reading) { row($0) }
                }
            }
            .padding(.top, 4).padding(.bottom, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.black.opacity(0.18))
        }
    }

    private func row(_ subagent: Subagent) -> some View {
        let isOpen = selection == subagent.id
        return VStack(alignment: .leading, spacing: 8) {
            Button { selection = isOpen ? nil : subagent.id } label: {
                HStack(spacing: 10) {
                    PixelSpriteView(sprite: CreatureLook.forSubagent(subagent.id).frames[0]).opacity(subagent.isRunning ? 1 : 0.45)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(subagent.name).font(.mono(12)).foregroundStyle(Palette.cream).lineLimit(1)
                        Text(subagent.isRunning ? subagent.activity.action ?? "Starting" : "Finished")
                            .font(.mono(10.5)).foregroundStyle(Palette.muted).lineLimit(1)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if isOpen {
                VStack(alignment: .leading, spacing: 10) {
                    if let action = subagent.activity.action {
                        DetailField(title: subagent.isRunning ? "Doing now" : "Last action", text: action, lines: 3)
                    }
                    if let message = subagent.activity.message { DetailField(title: "Latest message", text: message, lines: 8) }
                    if let prompt = subagent.activity.prompt { DetailField(title: "Its task", text: prompt, lines: 8) }
                    HStack(spacing: 4) {
                        if !subagent.kind.isEmpty { Text("\(subagent.kind), started") } else { Text("Started") }
                        Text(subagent.startedAt, format: .relative(presentation: .named))
                    }
                    .font(.mono(11)).foregroundStyle(Palette.muted)
                }
                .textSelection(.enabled)
                .padding(.leading, 24)
            }
        }
        .padding(.horizontal, 14).padding(.vertical, 5)
    }
}
