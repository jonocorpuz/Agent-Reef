import Foundation

nonisolated extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}

nonisolated extension BinaryFloatingPoint {
    /// Multiples of this, cut down to their fractional part, spread out evenly without looking regular.
    static var goldenRatio: Self { 0.618 }

    /// The part after the decimal point. Turns ever-growing time into a loop from 0 to 1.
    var fractionalPart: Self { truncatingRemainder(dividingBy: 1) }
}
