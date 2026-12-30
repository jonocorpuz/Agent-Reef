import SwiftUI

/// A project's name above its past agents.
struct ProjectCard: View {
    let group: ProjectGroup
    /// The id of the past agent showing its details.
    @Binding var opened: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(group.name)
                .font(.name)
                .foregroundStyle(Palette.gold)
                .padding(.horizontal, 14)
                .padding(.top, 12)
                .padding(.bottom, 4)
            ForEach(group.sessions) { PastAgentRow(session: $0, opened: $opened) }
        }
        .padding(.bottom, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pixelBlock()
    }
}
