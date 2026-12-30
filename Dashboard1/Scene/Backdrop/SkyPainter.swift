import Foundation

/// Dusk sky with clouds, the setting sun and far hills.
nonisolated struct SkyPainter: BackdropPainter {
    let layout: SceneLayout

    private let sky = ColorRamp([0x6F5C80, 0xB57A7C, 0xE5A678, 0xF7D79B])
    private let sunlight = PixelColor(0xFFF1C2)
    private let cloud = PixelColor(0xFFEBC4)
    private let hills = PixelColor(0x8E7186)

    init(layout: SceneLayout) { self.layout = layout }

    func paint(on canvas: inout PixelCanvas) {
        for y in 0..<layout.horizon {
            for x in 0..<canvas.width { canvas[x, y] = color(x, y) }
        }
    }

    private func color(_ x: Int, _ y: Int) -> PixelColor {
        if isHill(x, y) { return hills }

        var color = sky.color(at: Double(y) / Double(layout.horizon), x: x, y: y)
        if isCloud(x, y) { color = color.mixed(with: cloud, amount: 0.45) }

        let fromSun = hypot(Double(x - layout.sunX), Double(y - layout.sunY)) / layout.scale
        if fromSun < 8.5 { return sunlight }
        let isGlow = fromSun < 14 && (x + y).isMultiple(of: 2)
        return isGlow ? color.mixed(with: sunlight, amount: 0.4) : color
    }

    private func isCloud(_ x: Int, _ y: Int) -> Bool {
        guard y > layout.horizon / 4 else { return false }
        let shape = SceneNoise.smooth(Double(x) / 16, Double(y) / 2.6)
        let detail = SceneNoise.smooth(Double(x) / 5, Double(y))
        return shape * 0.7 + detail * 0.3 > 0.66
    }

    private func isHill(_ x: Int, _ y: Int) -> Bool {
        let height = 3 + SceneNoise.smooth(Double(x) / 22, 40) * 9 - Double(x) / 9
        return Double(layout.horizon - y) < height
    }
}
