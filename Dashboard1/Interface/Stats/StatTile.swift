import SwiftUI

/// One large number with a caption.
struct StatTile: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(.digits(22)).foregroundStyle(Palette.cream)
            Text(title).captionStyle(size: 10).lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .pixelBlock()
        .accessibilityElement(children: .combine)
    }
}
