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
