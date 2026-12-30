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

    /// Where things sit, as shares of the scene's height from the top.
    private static let horizonShare = 0.235
    private static let waterlineShare = 0.32
    /// The scene height at which distant scenery has its normal size.
    private static let normalHeight = 195.0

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
        horizon = Int(Double(self.height) * Self.horizonShare)
        waterline = Int(Double(self.height) * Self.waterlineShare)
        scale = max(1, Double(self.height) / Self.normalHeight)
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

    /// Rows of open sea between the horizon and the near water's edge.
    var surfaceDepth: Int { waterline - horizon }

    /// The columns of open water between the cliff and the island, where boats have room to sail.
    var openSea: Range<Int> {
        let clearance = 3
        let start = cliffReach(in: horizon..<waterline + 1) + clearance
        let end = islandX - Int(islandHalfWidth) - clearance
        return start..<max(start, end)
    }
}
