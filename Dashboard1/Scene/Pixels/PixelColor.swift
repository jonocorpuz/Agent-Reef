import SwiftUI

/// One pixel, laid out in memory in the order graphics chips prefer: blue, green, red, alpha.
/// Finished frames can then be copied to the screen as they are, so don't reorder these.
nonisolated struct PixelColor: Hashable, Sendable {
    var blue: UInt8
    var green: UInt8
    var red: UInt8
    var alpha: UInt8

    init(red: UInt8, green: UInt8, blue: UInt8, alpha: UInt8) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    init(_ hex: UInt32, opacity: Double = 1) {
        self.init(
            red: UInt8(hex >> 16 & 0xFF),
            green: UInt8(hex >> 8 & 0xFF),
            blue: UInt8(hex & 0xFF),
            alpha: Self.byte(opacity * 255))
    }

    /// Moves this color toward another. 0 keeps this one, 1 gives the other.
    func mixed(with other: PixelColor, amount: Double) -> PixelColor {
        PixelColor(
            red: Self.mix(red, other.red, amount),
            green: Self.mix(green, other.green, amount),
            blue: Self.mix(blue, other.blue, amount),
            alpha: alpha)
    }

    /// The same color, from invisible at 0 to solid at 1.
    func withOpacity(_ opacity: Double) -> PixelColor {
        PixelColor(red: red, green: green, blue: blue, alpha: Self.byte(opacity * 255))
    }

    private static func mix(_ from: UInt8, _ to: UInt8, _ amount: Double) -> UInt8 {
        byte(Double(from) + (Double(to) - Double(from)) * amount)
    }

    /// Keeps slightly wrong opacities and amounts from crashing.
    private static func byte(_ value: Double) -> UInt8 {
        UInt8(value.clamped(to: 0...255))
    }
}

nonisolated extension Color {
    init(_ pixel: PixelColor) {
        self.init(
            red: Double(pixel.red) / 255,
            green: Double(pixel.green) / 255,
            blue: Double(pixel.blue) / 255,
            opacity: Double(pixel.alpha) / 255)
    }
}
