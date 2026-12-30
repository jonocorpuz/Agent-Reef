import Foundation

/// Repeatable randomness: the same position always gives the same value from 0 to 1.
///
/// Where only one number varies, a `seed` picks an independent series, so that
/// for example the shape of the sand has nothing to do with the shape of the cliff.
nonisolated enum SceneNoise {
    static func random(_ index: Int, seed: Int) -> Double { random(index, seed) }

    static func smooth(_ x: Double, seed: Int) -> Double { smooth(x, Double(seed)) }

    static func random(_ x: Int, _ y: Int) -> Double {
        var hash = UInt32(truncatingIfNeeded: x &* 374_761_393 &+ y &* 668_265_263)
        hash = (hash ^ (hash >> 13)) &* 1_274_126_177
        return Double((hash ^ (hash >> 16)) & 0xFFFF) / 65535
    }

    /// Random values that change gradually, for shapes such as clouds, rock and sand.
    static func smooth(_ x: Double, _ y: Double) -> Double {
        let column = Int(x.rounded(.down)), row = Int(y.rounded(.down))
        let across = x - Double(column), down = y - Double(row)
        let top = random(column, row) * (1 - across) + random(column + 1, row) * across
        let bottom = random(column, row + 1) * (1 - across) + random(column + 1, row + 1) * across
        return top * (1 - down) + bottom * down
    }
}
