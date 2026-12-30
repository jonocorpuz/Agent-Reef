import SwiftUI

struct AgentRow: View {
    let agent: Agent

    var body: some View {
        HStack(spacing: 12) {
            PixelSpriteView(sprite: CreatureLook.forAgent(agent.id).frames[0]).frame(width: 42)
            VStack(alignment: .leading, spacing: 3) {
                Text(agent.name).font(.system(size: 13, weight: .semibold, design: .monospaced)).foregroundStyle(Palette.cream).lineLimit(1)
                Text(summary).font(.mono(11)).foregroundStyle(Palette.muted).lineLimit(1)
                HStack(spacing: 10) {
                    StatusTag(status: agent.status)
                    let helpers = agent.runningSubagents.count
                    if helpers > 0 {
                        Text("+ \(helpers) subagent\(helpers == 1 ? "" : "s")").font(.mono(11)).foregroundStyle(Palette.cream)
                    }
                }
            }
            Spacer(minLength: 0)
        }
        .contentShape(Rectangle())
    }

    private var summary: String {
        switch agent.status {
        case .waiting: agent.waitingFor.map { $0.prefix(1).uppercased() + $0.dropFirst() } ?? agent.activity.action ?? agent.project
        case .working: agent.activity.action ?? agent.project
        case .idle: agent.project
        }
    }
}

struct AgentsPanel: View {
    let agents: [Agent]
    @Binding var selection: String?

    var body: some View {
        VStack(spacing: 8) {
            if agents.isEmpty {
                EmptyNote(text: "The sea is quiet. Start Claude Code in a terminal and your agent will swim in.")
            }
            ForEach(agents) { agent in
                let isOpen = selection == agent.id
                VStack(alignment: .leading, spacing: 0) {
                    Button { selection = isOpen ? nil : agent.id } label: { AgentRow(agent: agent).padding(12) }
                        .buttonStyle(.plain)
                        .accessibilityHint(isOpen ? "Hides details" : "Shows details")
                    if isOpen { AgentDetails(agent: agent).padding([.horizontal, .bottom], 14) }
                    SubagentList(agent: agent, isParentOpen: isOpen, selection: $selection)
                }
                .pixelBlock(isOpen ? Palette.raised : Palette.panel)
            }
        }
    }
}

struct AgentDetails: View {
    let agent: Agent

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let action = agent.activity.action {
                field(agent.status == .working ? "Doing now" : "Last action", action, lines: 3)
            }
            if let prompt = agent.activity.prompt { field("You asked", prompt, lines: 4) }
            if let message = agent.activity.message { field("Latest message", message, lines: 8) }
            if !agent.activity.files.isEmpty {
                field("Files edited recently", agent.activity.files.map { ($0 as NSString).lastPathComponent }.joined(separator: "\n"), lines: 5)
            }
            field("Folder", (agent.folder as NSString).abbreviatingWithTildeInPath, lines: 2)
            HStack(spacing: 4) {
                Text(agent.isBackground ? "Background agent, started" : "Started")
                Text(agent.startedAt, format: .relative(presentation: .named))
            }
            .font(.mono(11)).foregroundStyle(Palette.muted)
        }
        .textSelection(.enabled)
    }

    private func field(_ title: String, _ text: String, lines: Int) -> some View {
        DetailField(title: title, text: text, lines: lines)
    }
}
