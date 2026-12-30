import Foundation

/// All the seaweed on the seabed, swaying in a slow current.
nonisolated struct Seaweed: SceneElement {
    /// Everything but the bend is worked out in advance, to keep drawing a frame cheap.
    private let fronds: [Frond]

    init(layout: SceneLayout) {
        fronds = GardenPlan(layout: layout).spots.flatMap { Self.fronds(at: $0, in: layout) }
    }

    func draw(on canvas: inout PixelCanvas, at moment: SceneMoment) {
        for frond in fronds { frond.draw(on: &canvas, at: moment.time) }
    }

    /// Grows the fronds of one plant side by side, the outer ones leaning outward.
    private static func fronds(at spot: GardenPlan.Spot, in layout: SceneLayout) -> [Frond] {
        guard case .seaweed(let species) = spot.item else { return [] }
        let coat = spot.isDistant ? species.coat.distant : species.coat
        let middle = Double(species.fronds - 1) / 2

        return (0..<species.fronds).map { index in
            func chance(_ salt: Int) -> Double { SceneNoise.random(spot.seed * 10 + index, salt) }
            let fromMiddle = Double(index) - middle
            let column = spot.column + Int((fromMiddle * species.frondSpacing).rounded())
            let heights = species.height
            return Frond(
                species: species,
                coat: coat,
                height: heights.lowerBound + Int(chance(61) * Double(heights.count)),
                column: column,
                footRow: layout.seabedRow(atColumn: column) + spot.inset,
                lean: species.spread * fromMiddle / max(middle, 1),
                // Nearly in step with its neighbors, as one current moves them all.
                phase: Double(spot.column) * 0.05 + chance(62) * 1.5)
        }
    }
}
