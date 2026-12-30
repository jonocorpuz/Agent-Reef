import SwiftUI

/// A titled block that holds a chart or a list.
struct StatsCard<Content: View>: View {
    let title: String
    var caption: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.pixel(17)).foregroundStyle(Palette.cream)
                if let caption { Text(caption).captionStyle() }
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .pixelBlock()
    }
}
