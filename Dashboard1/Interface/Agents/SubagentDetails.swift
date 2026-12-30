import SwiftUI

/// Everything known about a subagent, shown below its row.
struct SubagentDetails: View {
    let subagent: Subagent

    var body: some View {
        DetailStack {
            ActionField(action: subagent.activity.action, isCurrent: subagent.isRunning)
            MessageField(message: subagent.activity.message)
            DetailField(title: "Its task", text: subagent.activity.prompt, lines: 8)
            StartedLine(kind: subagent.kind.isEmpty ? nil : subagent.kind, date: subagent.startedAt)
        }
    }
}
