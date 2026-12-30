import Foundation

/// One seaweed plant: a few fronds side by side, swaying in a slow current.
nonisolated struct PlacedSeaweed {
    /// Everything but the bend is worked out in advance, to keep drawing a frame cheap.
    private let fronds: [Frond]

    init(_ species: SeaweedSpecies, at spot: GardenPlan.Spot, in layout: SceneLayout) {
        let coat = spot.isDistant ? species.coat.distant : species.coat
        let middle = Double(species.fronds - 1) / 2

        fronds = (0..<species.fronds).map { index in
            func chance(_ seed: Int) -> Double { SceneNoise.random(spot.seed * 10 + index, seed: seed) }
            let fromMiddle = Double(index) - middle
            let column = spot.column + Int((fromMiddle * species.frondSpacing).rounded())
            let heights = species.height
            return Frond(
                species: species,
                coat: coat,
                height: heights.lowerBound + Int(chance(61) * Double(heights.count)),
                column: column,
                footRow: layout.seabedRow(atColumn: column) + spot.inset,
                // The outer fronds lean outward.
                lean: species.spread * fromMiddle / max(middle, 1),
                // Nearly in step with its neighbors, as one current moves them all.
                phase: Double(spot.column) * 0.05 + chance(62) * 1.5)
        }
    }

    func draw(on canvas: inout PixelCanvas, at time: Double) {
        for frond in fronds { frond.draw(on: &canvas, at: time) }
    }
}
