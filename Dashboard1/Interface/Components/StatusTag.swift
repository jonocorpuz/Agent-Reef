import SwiftUI

/// A status as a colored square and its name.
struct StatusTag: View {
    let status: AgentStatus

    var body: some View {
        HStack(spacing: 5) {
            StatusSquare(status: status)
            Text(status.label).font(.pixel(13)).foregroundStyle(Palette.cream)
        }
    }
}

struct StatusSquare: View {
    let status: AgentStatus

    var body: some View {
        Rectangle().fill(Palette.status(status)).frame(width: 8, height: 8)
    }
}
