import SwiftUI

/// A flat block with a dark outline, a lit top edge and a thick lower edge, like a game button.
struct PixelBlock: ViewModifier {
    static let standardLedge: CGFloat = 4
    private static let outlineWidth: CGFloat = 2

    let fill: Color
    /// How far the shaded lower edge rises above the outline.
    let ledge: CGFloat

    func body(content: Content) -> some View {
        content
            .background(fill, ignoresSafeAreaEdges: [])
            .overlay(alignment: .top) { litEdge }
            .overlay(alignment: .bottom) { shadedEdge }
            .clipShape(PixelCorners())
            .overlay { outline }
    }

    private var litEdge: some View {
        Rectangle()
            .fill(.white.opacity(0.12))
            .frame(height: 2)
            .padding(.top, Self.outlineWidth)
            .allowsHitTesting(false)
    }

    private var shadedEdge: some View {
        Rectangle()
            .fill(.black.opacity(0.28))
            .frame(height: ledge + Self.outlineWidth)
            .allowsHitTesting(false)
    }

    private var outline: some View {
        PixelCorners()
            .strokeBorder(Palette.ink, lineWidth: Self.outlineWidth)
            .allowsHitTesting(false)
    }
}

extension View {
    func pixelBlock(_ fill: Color = Palette.panel, ledge: CGFloat = PixelBlock.standardLedge) -> some View {
        modifier(PixelBlock(fill: fill, ledge: ledge))
    }
}
