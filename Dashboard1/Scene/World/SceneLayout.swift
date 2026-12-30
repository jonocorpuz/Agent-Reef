import CoreGraphics
import Foundation

/// Where everything in the reef sits, measured in scene pixels from the top left.
nonisolated struct SceneLayout: Equatable, Sendable {
    /// How many points on screen one scene pixel covers.
    static let pixelSize: CGFloat = 4

    let width: Int
    let height: Int
    /// The part of the width that the side panel leaves uncovered.
    let openWidth: Int

    /// Where the sky meets the far sea.
    let horizon: Int
    /// The resting height of the near water's edge, where the view cuts below the surface.
    let waterline: Int
    /// Distant scenery grows with tall windows. 1 is the size at the default window height.
    let scale: Double

    init(width: Int, height: Int, openWidth: Int) {
        self.width = max(width, 1)
        self.height = max(height, 1)
        self.openWidth = openWidth.clamped(to: 1...self.width)
        horizon = Int(Double(self.height) * 0.235)
        waterline = Int(Double(self.height) * 0.32)
        scale = max(1, Double(self.height) / 195)
    }

    /// Sizes are rounded up so that dragging the window edge doesn't repaint the scenery at every step.
    init(size: CGSize, coveredWidth: CGFloat) {
        let columns = (size.width / Self.pixelSize / 16).rounded(.up) * 16
        let open = (max(0, size.width - coveredWidth) / Self.pixelSize / 4).rounded(.down) * 4
        self.init(
            width: Int(columns),
            height: Int((size.height / Self.pixelSize).rounded(.up)),
            openWidth: Int(open))
    }

    // MARK: Landmarks

    var sunX: Int { Int(Double(openWidth) * 0.36) }
    var sunY: Int { horizon - Int(7 * scale) }

    var islandX: Int { Int(Double(openWidth) * 0.80) }
    var islandHalfWidth: Double { 21 * scale }
    var islandHeight: Double { 11 * scale }

    /// Rows of open sea between the horizon and the near water's edge.
    var surfaceDepth: Int { waterline - horizon }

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

    /// The columns of open water between the cliff and the island, where boats have room to sail.
    var openSea: Range<Int> {
        let clearance = 3
        let cliff = (horizon...waterline).map(cliffWidth(atRow:)).max() ?? 0
        let start = Int(cliff) + clearance
        let end = islandX - Int(islandHalfWidth) - clearance
        return start..<max(start, end)
    }

    // MARK: Cliff

    /// Width of the cliff on the left at a given row.
    func cliffWidth(atRow y: Int) -> Double {
        8 + SceneNoise.smooth(Double(y) / 9, 11) * 9 + Double(y) / Double(height) * 4
    }

    /// The row where the cliff's grassy top begins at a given column.
    func cliffTop(atColumn x: Int) -> Double {
        Double(horizon) - 10 * scale + pow(Double(x) / 9, 2) + SceneNoise.smooth(Double(x) / 3, 31) * 2
    }

    /// The column where the near water meets the cliff.
    var shore: Double { cliffWidth(atRow: waterline) }

    // MARK: Seabed

    /// The first row of sand at a given column.
    ///
    /// Sand covers at most 12% of the height, which leaves room for the creatures that rest just above it.
    func seabedRow(atColumn x: Int) -> Int {
        let x = Double(x)
        let dunes = 0.5 + 0.3 * sin(x * 0.047 + 3.5) + 0.2 * sin(x * 0.113 + 2)
        // Stretching the noise past its limits flattens its peaks into shelves and its valleys into dips.
        let shelves = (SceneNoise.smooth(x / 30, 80) * 3 - 1).clamped(to: 0...1)
        let bumps = SceneNoise.smooth(x / 5, 23)
        let sandShare = 0.038 + dunes * 0.03 + shelves * 0.046 + bumps * 0.008
        return height - Int(Double(height) * min(sandShare, 0.12))
    }
}
