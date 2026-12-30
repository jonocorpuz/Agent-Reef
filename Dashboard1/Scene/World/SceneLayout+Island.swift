import Foundation

/// The island on the horizon.
nonisolated extension SceneLayout {
    var islandX: Int { Int(Double(openWidth) * 0.80) }
    var islandHalfWidth: Double { 21 * scale }
    var islandHeight: Double { 11 * scale }

    /// How far the island rises above the horizon at a column. Negative away from the island.
    func islandRise(atColumn x: Int) -> Double {
        let offset = Double(x - islandX) / islandHalfWidth
        return (1 - offset * offset) * islandHeight
    }

    /// The lowest row of island ground under something standing on it, so that nothing floats above a slope.
    func islandGround(under columns: Range<Int>) -> Int {
        let rise = min(islandRise(atColumn: columns.lowerBound), islandRise(atColumn: columns.upperBound - 1))
        return horizon - Int(rise)
    }
}
