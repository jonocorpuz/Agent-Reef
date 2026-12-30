import SwiftUI

/// Everything known about an agent, shown below its row.
struct AgentDetails: View {
    let agent: Agent

    var body: some View {
        DetailStack {
            ActionField(action: agent.activity.action, isCurrent: agent.status == .working)
            DetailField(title: "You asked", text: agent.activity.prompt, lines: 4)
            MessageField(message: agent.activity.message)
            DetailField(title: "Files edited recently", text: fileNames, lines: 5)
            DetailField(title: "Folder", text: shortFolder, lines: 2)
            StartedLine(kind: agent.isBackground ? "Background agent" : nil, date: agent.startedAt)
        }
    }

    /// One name per line, or nil when no files were edited.
    private var fileNames: String? {
        let names = agent.activity.files.map { ($0 as NSString).lastPathComponent }
        return names.isEmpty ? nil : names.joined(separator: "\n")
    }

    private var shortFolder: String { (agent.folder as NSString).abbreviatingWithTildeInPath }
}
