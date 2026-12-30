import SwiftUI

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
