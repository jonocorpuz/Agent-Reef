import Foundation

/// A rock, coral or small find, standing firmly on the sand.
nonisolated struct PlacedOrnament {
    private let sprite: PixelSprite
    private let left: Int
    private let top: Int

    /// How far distant things reach down behind the edge of the sand, so that no gap shows on a slope.
    private static let distantSink = 4

    init(_ ornament: Ornament, at spot: GardenPlan.Spot, in layout: SceneLayout) {
        sprite = ornament.sprite(variety: SceneNoise.random(spot.seed, seed: 51), isDistant: spot.isDistant)

        // On a slope the lower side counts. Otherwise that side would hang above the sand.
        let quarter = sprite.width / 4
        let sand = max(
            layout.seabedRow(atColumn: spot.column - quarter),
            layout.seabedRow(atColumn: spot.column + quarter))
        let foot = sand + (spot.isDistant ? Self.distantSink : spot.inset)

        left = spot.column - sprite.width / 2
        top = foot - sprite.height + 1
    }

    func draw(on canvas: inout PixelCanvas) {
        canvas.draw(sprite, x: left, y: top)
    }
}
