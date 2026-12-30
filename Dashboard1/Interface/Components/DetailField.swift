import SwiftUI

/// A gold title with text below it. Takes up no space when there is no text.
struct DetailField: View {
    let title: String
    let text: String?
    /// Longer text is cut off here. Nil shows all of it.
    var lines: Int?

    var body: some View {
        if let text {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.pixel(13)).foregroundStyle(Palette.gold)
                Text(text)
                    .bodyStyle(size: 11.5)
                    .lineLimit(lines)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
