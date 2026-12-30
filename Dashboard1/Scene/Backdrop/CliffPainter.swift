import Foundation

/// The cliff on the left. It is painted once dry and sunlit, and once as it looks under water.
nonisolated struct CliffPainter: BackdropPainter {
    enum Side { case above, below }

    private struct Shades {
        let edge: PixelColor
        let light: PixelColor
        let middle: PixelColor
        let dark: PixelColor

        static let dry = Shades(
            edge: PixelColor(0xC08A72), light: PixelColor(0x6B5561), middle: PixelColor(0x4E414F), dark: PixelColor(0x3C3441))
        static let submerged = Shades(
            edge: PixelColor(0x47685F), light: PixelColor(0x2A4348), middle: PixelColor(0x2A4348), dark: PixelColor(0x203439))
    }

    let layout: SceneLayout
    let side: Side

    private let grass = PixelColor(0x8FA862)
    private let grassShade = PixelColor(0x5F7F4F)

    init(layout: SceneLayout, side: Side) {
        self.layout = layout
        self.side = side
    }

    func paint(on canvas: inout PixelCanvas) {
        let shades = side == .above ? Shades.dry : .submerged
        for y in 0..<canvas.height {
            let width = layout.cliffWidth(atRow: y)
            for x in 0..<Int(width.rounded(.up)) {
                let belowTop = Double(y) - layout.cliffTop(atColumn: x)
                guard belowTop > 0 else { continue }
                if belowTop < 2.5 {
                    canvas.plot(x, y, belowTop < 1 ? grass : grassShade)
                } else {
                    canvas.plot(x, y, rock(x, y, isEdge: Double(x) > width - 1.5, shades))
                }
            }
        }
    }

    private func rock(_ x: Int, _ y: Int, isEdge: Bool, _ shades: Shades) -> PixelColor {
        if isEdge { return shades.edge }
        let grain = SceneNoise.smooth(Double(x) / 2.5, Double(y) / 2)
        if grain > 0.62 { return shades.light }
        return grain > 0.4 ? shades.middle : shades.dark
    }
}
