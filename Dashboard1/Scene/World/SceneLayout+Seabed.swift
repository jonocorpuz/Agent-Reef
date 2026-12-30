import Foundation

/// The shape of the sandy floor.
nonisolated extension SceneLayout {
    /// The most of the scene's height that sand may cover, which leaves room for the creatures that rest above it.
    private static let deepestSand = 0.12
    /// How much each part of the terrain adds, as shares of the scene's height.
    private static let baseShare = 0.038, duneShare = 0.03, shelfShare = 0.046, bumpShare = 0.008

    /// The first row of sand at a given column.
    func seabedRow(atColumn x: Int) -> Int {
        let x = Double(x)
        // Two waves of different length, so that the pattern isn't seen to repeat.
        let dunes = 0.5 + 0.3 * sin(x * 0.047 + 3.5) + 0.2 * sin(x * 0.113 + 2)
        // Stretching the noise past its limits flattens its peaks into shelves and its valleys into dips.
        let shelves = (SceneNoise.smooth(x / 30, seed: 80) * 3 - 1).clamped(to: 0...1)
        let bumps = SceneNoise.smooth(x / 5, seed: 23)

        let sandShare = Self.baseShare
            + dunes * Self.duneShare + shelves * Self.shelfShare + bumps * Self.bumpShare
        return height - Int(Double(height) * min(sandShare, Self.deepestSand))
    }
}
