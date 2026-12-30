import SwiftUI

/// Stands in for a panel's content when there is nothing to show.
struct EmptyNote: View {
    let text: String

    var body: some View {
        Text(text)
            .captionStyle(size: 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .pixelBlock()
    }
}
