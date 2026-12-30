import Foundation

/// Paints one part of the still scenery.
nonisolated protocol BackdropPainter {
    func paint(on canvas: inout PixelCanvas)
}

/// The still scenery, painted once per window size.
///
/// There are two complete versions: the world above the water and the world below it.
/// Each frame shows the first above the moving water's edge and the second under it, so
/// everything the waves pass in front of changes with them.
nonisolated struct Backdrop {
    private let above: PixelCanvas
    private let below: PixelCanvas

    init(layout: SceneLayout) {
        above = Self.painted(layout, by: [
            SkyPainter(layout: layout),
            IslandPainter(layout: layout),
            LighthousePainter(layout: layout),
            SeaSurfacePainter(layout: layout),
            CliffPainter(layout: layout, side: .above),
        ])
        below = Self.painted(layout, by: [
            UnderwaterPainter(layout: layout),
            CliffPainter(layout: layout, side: .below),
            GardenPainter(layout: layout, part: .distant),
            SeabedPainter(layout: layout),
            GardenPainter(layout: layout, part: .near),
        ])
    }

    private static func painted(_ layout: SceneLayout, by painters: [any BackdropPainter]) -> PixelCanvas {
        var canvas = PixelCanvas(width: layout.width, height: layout.height, fill: .ink)
        for painter in painters { painter.paint(on: &canvas) }
        return canvas
    }

    /// Joins both versions along the water's edge, given as one row per column.
    func draw(on canvas: inout PixelCanvas, surface: [Int]) {
        guard let highest = surface.min(), let lowest = surface.max() else { return }
        canvas.copyRows(0..<highest, from: above)
        canvas.copyRows(lowest..<canvas.height, from: below)
        // Only the few rows the waves move through need a choice per pixel.
        for y in highest..<lowest {
            for x in 0..<canvas.width {
                canvas[x, y] = y < surface[x] ? above[x, y] : below[x, y]
            }
        }
    }
}
