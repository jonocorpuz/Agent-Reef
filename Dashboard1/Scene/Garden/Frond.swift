import Foundation

/// One stalk or blade of seaweed, fixed at its foot and bending more toward its tip.
///
/// The picture never changes. Only its rows slide sideways, so everything else is worked out once.
nonisolated struct Frond {
    private struct Row {
        let y: Int
        /// How much of the full bend reaches this row. 0 at the foot, 1 at the tip.
        let bend: Double
        /// How far this row's swing trails behind the foot's, in radians.
        let delay: Double
        let pixels: [(x: Int, color: PixelColor)]
    }

    private let rows: [Row]
    /// Columns the tip stands to the side when the water is still.
    private let lean: Double
    private let reach: Double
    /// Radians per second.
    private let swingSpeed: Double
    /// Where in its swing the frond is at time zero, in radians.
    private let phase: Double

    init(species: SeaweedSpecies, coat: GardenCoat, height: Int, column: Int, footRow: Int, lean: Double, phase: Double) {
        let sprite = PixelSprite(species.anatomy.art(height: height), legend: coat.legend)
        rows = (0..<sprite.height).map { row in
            let height = Double(sprite.height - 1 - row)
            let progress = height / Double(sprite.height)
            return Row(
                y: footRow - Int(height),
                // Squared, so that the foot stays put and most of the bend is near the tip.
                bend: progress * progress,
                delay: height * species.sway.ripple,
                pixels: Self.visiblePixels(of: sprite, row: row, left: column - sprite.width / 2))
        }
        reach = species.sway.reach
        swingSpeed = 2 * .pi / species.sway.period
        self.lean = lean
        self.phase = phase
    }

    private static func visiblePixels(of sprite: PixelSprite, row: Int, left: Int) -> [(x: Int, color: PixelColor)] {
        (0..<sprite.width)
            .map { (x: left + $0, color: sprite[$0, row]) }
            .filter { $0.color.alpha > 0 }
    }

    func draw(on canvas: inout PixelCanvas, at time: Double) {
        let swing = time * swingSpeed + phase
        for row in rows {
            let shift = Int(((lean + reach * sin(swing - row.delay)) * row.bend).rounded())
            for pixel in row.pixels { canvas.plot(pixel.x + shift, row.y, pixel.color) }
        }
    }
}
