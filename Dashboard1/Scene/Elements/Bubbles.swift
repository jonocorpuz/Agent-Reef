import Foundation

/// Slow bubbles that drift from the seabed to just under the surface.
nonisolated struct Bubbles: SceneElement {
    private struct Bubble {
        let column: Double
        /// The row of sand it rises from.
        let seabed: Int
        /// How far along its climb it is when the clock starts, from 0 to 1.
        let headStart: Double
    }

    private static let count = 16
    private static let climbsPerSecond = 0.025
    /// Multiples of the golden ratio spread evenly without looking regular.
    private static let goldenRatio = 0.618

    private let bubbles: [Bubble]
    private let highestRow: Int
    private let color = PixelColor(0xF1E3BF, opacity: 0.35)

    init(layout: SceneLayout) {
        highestRow = layout.waterline + 6
        bubbles = (0..<Self.count).map { index in
            let spread = (Double(index) * Self.goldenRatio).truncatingRemainder(dividingBy: 1)
            let column = Double(layout.openWidth) * spread
            return Bubble(
                column: column,
                seabed: layout.seabedRow(atColumn: Int(column)),
                headStart: Double(index) * 0.37)
        }
    }

    func draw(on canvas: inout PixelCanvas, at moment: SceneMoment) {
        for bubble in bubbles {
            let climb = (moment.time * Self.climbsPerSecond + bubble.headStart).truncatingRemainder(dividingBy: 1)
            let wobble = sin(climb * 20) * 1.5
            let row = bubble.seabed - Int(Double(bubble.seabed - highestRow) * climb)
            canvas.plot(Int(bubble.column + wobble), row, color)
        }
    }
}
