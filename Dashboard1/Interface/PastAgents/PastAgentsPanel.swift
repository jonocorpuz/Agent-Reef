import SwiftUI

/// Agents that are no longer running, searchable and grouped by project.
struct PastAgentsPanel: View {
    let sessions: [PastSession]
    @State private var search = ""
    @State private var opened: String?

    var body: some View {
        let groups = ProjectGroup.groups(of: sessions, matching: search)
        VStack(alignment: .leading, spacing: 8) {
            searchField
            if groups.isEmpty {
                EmptyNote(text: search.isEmpty ? "No past agents yet." : "Nothing matches \u{201C}\(search)\u{201D}.")
            }
            ForEach(groups) { ProjectCard(group: $0, opened: $opened) }
        }
    }

    private var searchField: some View {
        TextField("Search past agents", text: $search)
            .textFieldStyle(.plain)
            .bodyStyle(size: 13)
            .padding(12)
            .pixelBlock(Palette.raised, ledge: 0)
    }
}
