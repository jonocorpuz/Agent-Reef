import CoreText
import SwiftUI

/// The pixel font that ships inside the app.
nonisolated enum PixelFont {
    fileprivate static let family = "Pixelify Sans"
    private static let fileName = "PixelifySans"

    /// Makes the font available to this app. Call it once, before any text is drawn.
    static func register() {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "ttf") else { return }
        CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    }
}

nonisolated extension Font {
    static func pixel(_ size: CGFloat) -> Font { .custom(PixelFont.family, fixedSize: size) }

    static func mono(_ size: CGFloat) -> Font { .system(size: size, design: .monospaced) }

    /// For numbers: the pixel font's 2, 5 and 8 are too easy to mix up.
    static func digits(_ size: CGFloat) -> Font { .system(size: size, weight: .bold, design: .monospaced) }

    /// For the names of agents and projects.
    static let name = Font.system(size: 13, weight: .semibold, design: .monospaced)
}
