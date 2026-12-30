import Foundation

/// The sandy floor.
nonisolated struct SeabedPainter: BackdropPainter {
    let layout: SceneLayout

    private let crest = PixelColor(0xA8946C)
    private let sand = PixelColor(0x7B7058)
    private let pebble = PixelColor(0x5E5B4C)
    private let shade = PixelColor(0x64604F)

    init(layout: SceneLayout) { self.layout = layout }

    func paint(on canvas: inout PixelCanvas) {
        for x in 0..<canvas.width {
            let top = layout.seabedRow(atColumn: x)
            for y in max(0, top)..<canvas.height { canvas[x, y] = color(x, y, depth: y - top) }
        }
    }

    private func color(_ x: Int, _ y: Int, depth: Int) -> PixelColor {
        if depth == 0 { return crest }
        if depth > 4, (x + y).isMultiple(of: 2) { return shade }
        return SceneNoise.random(x, y) > 0.86 ? pebble : sand
    }
}
