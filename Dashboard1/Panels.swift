import SwiftUI

struct StatusTag: View {
    let status: AgentStatus
    var body: some View {
        HStack(spacing: 5) {
            Rectangle().fill(Palette.status(status)).frame(width: 8, height: 8)
            Text(status.label).font(.pixel(13)).foregroundStyle(Palette.cream)
        }
    }
}

struct EmptyNote: View {
    let text: String
    var body: some View {
        Text(text).font(.mono(12)).foregroundStyle(Palette.muted)
            .frame(maxWidth: .infinity, alignment: .leading).padding(14).pixelBlock()
    }
}

// MARK: Agents

struct AgentRow: View {
    let agent: Agent

    var body: some View {
        HStack(spacing: 12) {
            CreatureView(id: agent.id).frame(width: 42)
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
                    MinnowView(id: subagent.id).opacity(subagent.isRunning ? 1 : 0.45)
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

struct DetailField: View {
    let title: String
    let text: String
    let lines: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.pixel(13)).foregroundStyle(Palette.gold)
            Text(text).font(.mono(11.5)).foregroundStyle(Palette.cream).lineLimit(lines)
                .fixedSize(horizontal: false, vertical: true)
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

// MARK: Stats

struct StatsPanel: View {
    let history: History
    @State private var hovered: Date?

    var body: some View {
        let today = history.days.last
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                tile("Replies today", compactNumber(today?.replies ?? 0))
                tile("Sessions today", compactNumber(today?.sessions ?? 0))
                tile("Day streak", "\(history.streak)")
            }
            chart
            models
        }
    }

    private func tile(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(.digits(22)).foregroundStyle(Palette.cream)
            Text(title).font(.mono(10)).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10).padding(.top, 8).padding(.bottom, 12)
        .pixelBlock()
        .accessibilityElement(children: .combine)
    }

    private var chart: some View {
        let peak = max(history.days.map(\.outputTokens).max() ?? 0, 1)
        let shown = history.days.first { $0.day == hovered }
        let total = history.days.reduce(0) { $0 + $1.outputTokens }
        return VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Tokens written").font(.pixel(17)).foregroundStyle(Palette.cream)
                Text(shown.map { "\($0.day.formatted(.dateTime.month().day())): \(compactNumber($0.outputTokens)) tokens, \($0.replies) \($0.replies == 1 ? "reply" : "replies")" }
                     ?? "\(compactNumber(total)) in the last 14 days")
                    .font(.mono(11)).foregroundStyle(Palette.muted)
            }
            HStack(alignment: .bottom, spacing: 4) {
                ForEach(history.days) { day in
                    // Whole 4-point blocks keep the bars on the pixel grid.
                    let blocks = (Double(day.outputTokens) / Double(peak) * 28).rounded(.up)
                    VStack(spacing: 0) {
                        Spacer(minLength: 0)
                        Rectangle()
                            .fill(day.outputTokens == 0 ? Palette.muted.opacity(0.4) : (hovered == day.day ? Palette.cream : Palette.gold))
                            .frame(height: max(2, blocks * 4))
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                    .onHover { inside in
                        if inside { hovered = day.day } else if hovered == day.day { hovered = nil }
                    }
                    .accessibilityElement()
                    .accessibilityLabel(day.day.formatted(date: .abbreviated, time: .omitted))
                    .accessibilityValue("\(day.outputTokens) tokens")
                }
            }
            .frame(height: 112)
            HStack {
                Text(history.days.first?.day.formatted(.dateTime.month().day()) ?? "")
                Spacer()
                Text("Today")
            }
            .font(.mono(10)).foregroundStyle(Palette.muted)
        }
        .padding(14).pixelBlock()
    }

    private var models: some View {
        let peak = max(history.models.first?.outputTokens ?? 0, 1)
        return VStack(alignment: .leading, spacing: 10) {
            Text("By model, last 14 days").font(.pixel(17)).foregroundStyle(Palette.cream)
            if history.models.isEmpty {
                Text("No replies in this period.").font(.mono(11)).foregroundStyle(Palette.muted)
            }
            ForEach(history.models) { model in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(modelName(model.model))
                        Spacer()
                        Text(compactNumber(model.outputTokens))
                    }
                    .font(.mono(11)).foregroundStyle(Palette.cream)
                    GeometryReader { geometry in
                        Rectangle().fill(Palette.sea)
                            .frame(width: max(4, geometry.size.width * Double(model.outputTokens) / Double(peak)))
                    }
                    .frame(height: 8).background(Palette.raised)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14).pixelBlock()
    }
}

// MARK: Past agents

struct PastAgentsPanel: View {
    let sessions: [PastSession]
    @State private var search = ""
    @State private var opened: String?

    private var groups: [(project: String, sessions: [PastSession])] {
        let matches = search.isEmpty ? sessions : sessions.filter {
            $0.title.localizedStandardContains(search) || $0.project.localizedStandardContains(search)
                || ($0.lastPrompt ?? "").localizedStandardContains(search)
        }
        // Sessions arrive newest first, so projects end up ordered by latest activity too.
        return Dictionary(grouping: matches, by: \.folder)
            .map { (projectName($0.key), $0.value) }
            .sorted { $0.1[0].lastActive > $1.1[0].lastActive }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            TextField("Search past agents", text: $search)
                .textFieldStyle(.plain).font(.mono(13)).foregroundStyle(Palette.cream)
                .padding(12).pixelBlock(Palette.raised, ledge: 0)
            if groups.isEmpty {
                EmptyNote(text: search.isEmpty ? "No past agents yet." : "Nothing matches \u{201C}\(search)\u{201D}.")
            }
            ForEach(groups, id: \.sessions[0].folder) { group in
                VStack(alignment: .leading, spacing: 0) {
                    Text(group.project).font(.system(size: 13, weight: .semibold, design: .monospaced)).foregroundStyle(Palette.gold)
                        .padding(.horizontal, 14).padding(.top, 12).padding(.bottom, 4)
                    ForEach(group.sessions) { row($0) }
                }
                .padding(.bottom, 10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .pixelBlock()
            }
        }
    }

    private func row(_ session: PastSession) -> some View {
        let isOpen = opened == session.id
        return Button { opened = isOpen ? nil : session.id } label: {
            VStack(alignment: .leading, spacing: 3) {
                Text(session.title).font(.mono(12)).foregroundStyle(Palette.cream).lineLimit(isOpen ? 4 : 1)
                HStack(spacing: 4) {
                    Text(session.lastActive, format: .relative(presentation: .named))
                    if !session.subagents.isEmpty {
                        Text("· \(session.subagents.count) subagent\(session.subagents.count == 1 ? "" : "s")")
                    }
                    Spacer()
                    Text("\(compactNumber(session.outputTokens)) tokens")
                }
                .font(.mono(10.5)).foregroundStyle(Palette.muted)
                if isOpen, let prompt = session.lastPrompt {
                    Text("Last asked").font(.pixel(13)).foregroundStyle(Palette.gold).padding(.top, 4)
                    Text(prompt).font(.mono(11)).foregroundStyle(Palette.cream).lineLimit(8)
                }
                if isOpen, !session.subagents.isEmpty {
                    Text("Subagents").font(.pixel(13)).foregroundStyle(Palette.gold).padding(.top, 4)
                    ForEach(Array(session.subagents.enumerated()), id: \.offset) { _, name in
                        Text(name).font(.mono(11)).foregroundStyle(Palette.cream)
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .padding(.horizontal, 14).padding(.vertical, 6)
            .background(isOpen ? Palette.raised : .clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(isOpen ? "Expanded" : "Collapsed")
    }
}
