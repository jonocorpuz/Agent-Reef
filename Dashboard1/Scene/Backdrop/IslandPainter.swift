import Foundation

/// The rocky island on the horizon, topped with grass.
nonisolated struct IslandPainter: BackdropPainter {
    let layout: SceneLayout

    private let grass = PixelColor.islandGrass
    private let rock = PixelColor(0x54434F)
    private let litRock = PixelColor(0x6A5560)

    init(layout: SceneLayout) { self.layout = layout }

    func paint(on canvas: inout PixelCanvas) {
        let reach = Int(layout.islandHalfWidth) + 4
        for x in max(0, layout.islandX - reach)..<min(canvas.width, layout.islandX + reach) {
            let rise = layout.islandRise(atColumn: x)
            let roughness = SceneNoise.smooth(Double(x) / 3, 7) * 2
            for height in stride(from: 1, to: rise + roughness, by: 1) {
                canvas.plot(x, layout.horizon - Int(height), color(x, height: height, rise: rise))
            }
        }
    }

    private func color(_ x: Int, height: Double, rise: Double) -> PixelColor {
        if height > rise - 2 { return grass }
        return SceneNoise.smooth(Double(x) / 3, height / 1.5) > 0.5 ? litRock : rock
    }
}
