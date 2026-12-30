import Foundation

/// A gradient in flat bands whose edges are blended with a checker pattern, as old games did.
nonisolated struct ColorRamp: Sendable {
    let stops: [PixelColor]
    var bands = 14.0

    private static let ditherSize = 4
    private static let dither: [Double] = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

    init(_ stops: [UInt32]) {
        self.stops = stops.map { PixelColor($0) }
    }

    /// `progress` runs from 0 to 1. The pixel's position picks its place in the checker pattern.
    func color(at progress: Double, x: Int, y: Int) -> PixelColor {
        let size = Self.ditherSize
        let threshold = Self.dither[(y % size) * size + x % size] / Double(size * size)
        let banded = ((progress * bands + threshold).rounded(.down) / bands).clamped(to: 0...0.9999)
        let position = banded * Double(stops.count - 1)
        let index = Int(position)
        return stops[index].mixed(with: stops[index + 1], amount: position - Double(index))
    }
}

nonisolated extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
