import Foundation

/// The water below the surface, darkening with depth and crossed by slanted light.
nonisolated struct UnderwaterPainter: BackdropPainter {
    let layout: SceneLayout

    private let water = ColorRamp([0x6BA5A0, 0x43808A, 0x2B5C6C, 0x1A3D4D, 0x142E3C])
    private let light = PixelColor(0xCDEBDD)
    private let lightReach = 0.6

    init(layout: SceneLayout) { self.layout = layout }

    func paint(on canvas: inout PixelCanvas) {
        // Painted from above the resting waterline, because the waves rise over it.
        for y in max(0, layout.waterline - WaveModel.reach)..<canvas.height {
            for x in 0..<canvas.width { canvas[x, y] = color(x, y) }
        }
    }

    private func color(_ x: Int, _ y: Int) -> PixelColor {
        let depth = max(0, Double(y - layout.waterline) / Double(max(layout.height - layout.waterline, 1)))
        let color = water.color(at: depth, x: x, y: y)
        let isLit = SceneNoise.smooth(Double(x) / 9 + Double(y) / 26, 3) > 0.68
        guard isLit, depth < lightReach else { return color }
        return color.mixed(with: light, amount: 0.10 * (1 - depth / lightReach))
    }
}
