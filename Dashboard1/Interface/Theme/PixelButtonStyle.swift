import SwiftUI

/// A chunky button that sinks when pressed.
struct PixelButtonStyle: ButtonStyle {
    static let standard = PixelButtonStyle(fill: Palette.raised, text: Palette.cream)
    /// For the main action, or the selected choice.
    static let prominent = PixelButtonStyle(fill: Palette.cream, text: Palette.ink)
    /// For choices that aren't selected.
    static let quiet = PixelButtonStyle(fill: Palette.panel, text: Palette.cream)

    let fill: Color
    let text: Color

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.pixel(15))
            .foregroundStyle(text)
            .padding(.horizontal, 12)
            .padding(.top, 8)
            .padding(.bottom, 11)
            .pixelBlock(fill, ledge: configuration.isPressed ? 0 : PixelBlock.standardLedge)
            .offset(y: configuration.isPressed ? 2 : 0)
            .contentShape(Rectangle())
    }
}
