import Foundation

/// The bright line along the near water's edge, with lighter water just beneath it.
nonisolated struct Foam: SceneElement {
    let layout: SceneLayout

    private let foam = PixelColor(0xF3F4DF)
    private let shallows = PixelColor(0x9CCBBE, opacity: 0.7)
    private let washOnRock = PixelColor(0xC6DDD0, opacity: 0.8)
    /// Waves at least this far above the resting waterline get a thicker crest.
    private let crestHeight = 3

    init(layout: SceneLayout) { self.layout = layout }

    func draw(on canvas: inout PixelCanvas, at moment: SceneMoment) {
        let shore = Int(layout.shore)
        var previous = moment.surface.first ?? layout.waterline
        for (x, row) in moment.surface.enumerated() {
            // Fill the step up or down from the last column too, so the line never breaks.
            let top = min(row, previous), bottom = max(row, previous)
            canvas.fill(x: x, y: top, height: max(1, bottom - top), x < shore ? washOnRock : foam)
            if x >= shore {
                canvas.fill(x: x, y: bottom + 1, height: 2, shallows)
                if layout.waterline - row >= crestHeight { canvas.plot(x, row + 1, foam) }
            }
            previous = row
        }
    }
}
