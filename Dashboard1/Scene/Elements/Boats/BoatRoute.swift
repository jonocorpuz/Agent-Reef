import Foundation

/// A stretch of water that one boat sails back and forth on, slowing down to turn at each end.
nonisolated struct BoatRoute {
    enum Heading { case left, right, turning }

    struct Position {
        /// The middle of the boat.
        let x: Int
        let heading: Heading
    }

    /// The columns between which the middle of the boat moves.
    let columns: ClosedRange<Int>
    /// The row on which the boat floats.
    let row: Int
    let secondsPerRoundTrip: Double
    /// Boats with opposite values always sail in opposite directions.
    let startsLeftward: Bool

    private static let secondsToTurn = 4.0

    func position(at time: Double) -> Position {
        let progress = (time / secondsPerRoundTrip).truncatingRemainder(dividingBy: 1)
        let angle = progress * 2 * .pi + (startsLeftward ? .pi : 0)
        let middle = Double(columns.lowerBound + columns.upperBound) / 2
        let reach = Double(columns.upperBound - columns.lowerBound) / 2
        // The slope of a sine is its cosine, so that gives the speed, from -1 (left) to 1 (right).
        return Position(x: Int((middle + reach * sin(angle)).rounded()), heading: heading(atSpeed: cos(angle)))
    }

    /// The share of its top speed that a boat drops below for as long as a turn takes.
    private var turningSpeed: Double { sin(.pi * Self.secondsToTurn / secondsPerRoundTrip) }

    private func heading(atSpeed speed: Double) -> Heading {
        if abs(speed) < turningSpeed { return .turning }
        return speed > 0 ? .right : .left
    }
}
