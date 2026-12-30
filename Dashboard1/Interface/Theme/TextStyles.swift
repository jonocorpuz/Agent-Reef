import SwiftUI

/// Combinations of font and color that several panels use.
extension View {
    /// Small gray text for supporting information.
    func captionStyle(size: CGFloat = 11) -> some View {
        font(.mono(size)).foregroundStyle(Palette.muted)
    }

    /// Small bright text for things worth reading in full.
    func bodyStyle(size: CGFloat = 11) -> some View {
        font(.mono(size)).foregroundStyle(Palette.cream)
    }
}
