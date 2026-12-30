import Foundation

/// The rocks, corals and small finds on the seabed.
nonisolated struct GardenPainter: BackdropPainter {
    /// Distant things are painted before the sand, which then covers their feet. Near things stand on top of it.
    enum Part { case distant, near }

    let layout: SceneLayout
    let part: Part

    /// How far distant things reach down behind the edge of the sand, so that no gap shows on a slope.
    private let distantSink = 4

    init(layout: SceneLayout, part: Part) {
        self.layout = layout
        self.part = part
    }

    func paint(on canvas: inout PixelCanvas) {
        for spot in GardenPlan(layout: layout).spots where spot.isDistant == (part == .distant) {
            guard case .ornament(let ornament) = spot.item else { continue }
            let sprite = ornament.sprite(variety: SceneNoise.random(spot.seed, 51), isDistant: spot.isDistant)
            let footRow = footRow(of: sprite, at: spot)
            canvas.draw(sprite, x: spot.column - sprite.width / 2, y: footRow - sprite.height + 1)
        }
    }

    private func footRow(of sprite: PixelSprite, at spot: GardenPlan.Spot) -> Int {
        // On a slope the lower side counts. Otherwise that side would hang above the sand.
        let quarter = sprite.width / 4
        let sand = max(
            layout.seabedRow(atColumn: spot.column - quarter),
            layout.seabedRow(atColumn: spot.column + quarter))
        return sand + (part == .distant ? distantSink : spot.inset)
    }
}
