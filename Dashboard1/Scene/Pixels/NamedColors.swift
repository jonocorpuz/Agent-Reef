import Foundation

/// Colors shared by several drawings, or by the scene and the interface.
/// Colors used in only one place stay next to the drawing that uses them.
nonisolated extension PixelColor {
    static let clear = PixelColor(red: 0, green: 0, blue: 0, alpha: 0)
    static let white = PixelColor(0xFFFFFF)

    /// Outlines and dark text.
    static let ink = PixelColor(0x141C22)
    static let panel = PixelColor(0x1E2A31)
    static let raisedPanel = PixelColor(0x2B3B43)
    static let cream = PixelColor(0xF1E3BF)
    static let muted = PixelColor(0xA9B8B4)

    static let gold = PixelColor(0xF2B84B)
    static let coral = PixelColor(0xE0715C)
    static let sea = PixelColor(0x62B5A5)
    static let blue = PixelColor(0x6C9BD2)

    static let islandGrass = PixelColor(0x6E8F56)
    static let ripple = PixelColor(0x2F6B75)
}
