import Foundation

/// The cliff on the left, from the seabed to just above the horizon.
nonisolated extension SceneLayout {
    /// Width of the cliff at a given row. Jagged, and a little wider toward the seabed.
    func cliffWidth(atRow y: Int) -> Double {
        let jaggedness = SceneNoise.smooth(Double(y) / 9, seed: 11) * 9
        let widening = Double(y) / Double(height) * 4
        return 8 + jaggedness + widening
    }

    /// The first column that the cliff leaves free on all of the given rows.
    func cliffReach(in rows: Range<Int>) -> Int {
        Int(rows.map(cliffWidth(atRow:)).max() ?? 0)
    }

    /// The row where the cliff's grassy top begins at a given column. It slopes down toward the sea.
    func cliffTop(atColumn x: Int) -> Double {
        let slope = pow(Double(x) / 9, 2)
        let unevenness = SceneNoise.smooth(Double(x) / 3, seed: 31) * 2
        return Double(horizon) - 10 * scale + slope + unevenness
    }

    /// The column where the near water meets the cliff.
    var shore: Double { cliffWidth(atRow: waterline) }
}
