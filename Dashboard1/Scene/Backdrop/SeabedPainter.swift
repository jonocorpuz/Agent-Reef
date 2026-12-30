import Foundation

/// The sandy floor: bright along its crest, darker with depth and on slopes that face away from the light.
nonisolated struct SeabedPainter: BackdropPainter {
    let layout: SceneLayout

    private let sand = ColorRamp([0xB39F74, 0x8E8062, 0x716A57, 0x565950, 0x3F4B4B])
    private let crest = PixelColor(0xD0BA88)
    private let shadedCrest = PixelColor(0x9C8C69)
    private let ripple = PixelColor(0x4C5250)
    private let pebble = PixelColor(0xAE9F7C)

    /// Rows of sand over which the color runs from its lightest to its darkest.
    private var fadeDepth: Double { 22 * layout.scale }
    /// How many columns to each side are compared to find the slope of the sand.
    private let slopeReach = 7

    init(layout: SceneLayout) { self.layout = layout }

    func paint(on canvas: inout PixelCanvas) {
        for x in 0..<canvas.width {
            let top = layout.seabedRow(atColumn: x)
            let shadow = shadow(atColumn: x)
            for y in max(0, top)..<canvas.height {
                canvas[x, y] = color(x, y, depth: y - top, shadow: shadow)
            }
        }
    }

    /// How far a slope is turned from the light, which falls from the upper left. 1 is fully away, -1 fully toward it.
    private func shadow(atColumn x: Int) -> Double {
        let drop = layout.seabedRow(atColumn: x + slopeReach) - layout.seabedRow(atColumn: x - slopeReach)
        return (Double(drop) / Double(slopeReach)).clamped(to: -1...1)
    }

    private func color(_ x: Int, _ y: Int, depth: Int, shadow: Double) -> PixelColor {
        if depth == 0 { return shadow > 0.4 ? shadedCrest : crest }
        if SceneNoise.random(x, y) > 0.99 { return pebble }

        let darkness = Double(depth) / fadeDepth + shadow * 0.16
        let color = sand.color(at: max(0, darkness), x: x, y: y)
        return isRipple(x, depth: depth) ? color.mixed(with: ripple, amount: 0.45) : color
    }

    /// Broken lines that follow the shape of the sand, as a current leaves behind.
    private func isRipple(_ x: Int, depth: Int) -> Bool {
        depth % 4 == 3 && SceneNoise.smooth(Double(x) / 5, Double(depth)) > 0.58
    }
}
