import AppKit
import CoreText
import SwiftUI

nonisolated enum Palette {
    static let ink = Color(PixelColor.ink)
    static let panel = Color(PixelColor.panel)
    static let raised = Color(PixelColor.raisedPanel)
    static let cream = Color(PixelColor.cream)
    static let muted = Color(PixelColor.muted)
    static let gold = Color(PixelColor.gold)
    static let coral = Color(PixelColor.coral)
    static let sea = Color(PixelColor.sea)
    static let blue = Color(PixelColor.blue)

    static func status(_ status: AgentStatus) -> Color {
        switch status {
        case .waiting: coral
        case .working: gold
        case .idle: blue
        }
    }
}

nonisolated enum PixelFont {
    static func register() {
        guard let url = Bundle.main.url(forResource: "PixelifySans", withExtension: "ttf") else { return }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }
}

nonisolated extension Font {
    static func pixel(_ size: CGFloat) -> Font { .custom("Pixelify Sans", fixedSize: size) }
    /// For numbers: the pixel font's 2, 5 and 8 are too easy to mix up.
    static func digits(_ size: CGFloat) -> Font { .system(size: size, weight: .bold, design: .monospaced) }
    static func mono(_ size: CGFloat) -> Font { .system(size: size, design: .monospaced) }
}

/// A rectangle with one pixel missing from each corner.
nonisolated struct PixelCorners: InsettableShape {
    var notch: CGFloat = 4
    var inset: CGFloat = 0

    func inset(by amount: CGFloat) -> PixelCorners { PixelCorners(notch: notch, inset: inset + amount) }

    func path(in rect: CGRect) -> Path {
        let r = rect.insetBy(dx: inset, dy: inset)
        return Path { path in
            path.addLines([
                CGPoint(x: r.minX + notch, y: r.minY), CGPoint(x: r.maxX - notch, y: r.minY),
                CGPoint(x: r.maxX - notch, y: r.minY + notch), CGPoint(x: r.maxX, y: r.minY + notch),
                CGPoint(x: r.maxX, y: r.maxY - notch), CGPoint(x: r.maxX - notch, y: r.maxY - notch),
                CGPoint(x: r.maxX - notch, y: r.maxY), CGPoint(x: r.minX + notch, y: r.maxY),
                CGPoint(x: r.minX + notch, y: r.maxY - notch), CGPoint(x: r.minX, y: r.maxY - notch),
                CGPoint(x: r.minX, y: r.minY + notch), CGPoint(x: r.minX + notch, y: r.minY + notch),
            ])
            path.closeSubpath()
        }
    }
}

/// A flat block with a dark outline, a lit top edge and a thick lower edge, like a game button.
struct PixelBlock: ViewModifier {
    var fill = Palette.panel
    var ledge: CGFloat = 4

    func body(content: Content) -> some View {
        content
            .background(fill, ignoresSafeAreaEdges: [])
            .overlay(alignment: .top) {
                Rectangle().fill(.white.opacity(0.12)).frame(height: 2).padding(.top, 2).allowsHitTesting(false)
            }
            .overlay(alignment: .bottom) { Rectangle().fill(.black.opacity(0.28)).frame(height: ledge + 2).allowsHitTesting(false) }
            .clipShape(PixelCorners())
            .overlay { PixelCorners().strokeBorder(Palette.ink, lineWidth: 2).allowsHitTesting(false) }
    }
}

extension View {
    func pixelBlock(_ fill: Color = Palette.panel, ledge: CGFloat = 4) -> some View {
        modifier(PixelBlock(fill: fill, ledge: ledge))
    }
}

struct PixelButtonStyle: ButtonStyle {
    var fill = Palette.raised
    var text = Palette.cream

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.pixel(15))
            .foregroundStyle(text)
            .padding(.horizontal, 12)
            .padding(.top, 8)
            .padding(.bottom, 11)
            .pixelBlock(fill, ledge: configuration.isPressed ? 0 : 4)
            .offset(y: configuration.isPressed ? 2 : 0)
            .contentShape(Rectangle())
    }
}
