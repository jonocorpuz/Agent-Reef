import CoreGraphics

/// Which water a creature lives in, decided by what its agent is doing.
///
/// The depths fit between the waterline and the highest sand, both set in `SceneLayout`.
nonisolated struct Habitat {
    /// Share of the scene's height, from the top.
    private let depth: ClosedRange<Double>
    /// Scene pixels per second.
    let speed: CGFloat

    /// Columns kept free beside the cliff and the side panel. Half a large creature fits in them.
    private static let margin = 10

    init(status: AgentStatus) {
        switch status {
        case .waiting: (depth, speed) = (0.37...0.46, 0)
        case .working: (depth, speed) = (0.46...0.67, 8.5)
        case .idle: (depth, speed) = (0.67...0.89, 1.75)
        }
    }

    func area(in layout: SceneLayout) -> CGRect {
        let left = layout.cliffReach(in: layout.waterline..<layout.height) + Self.margin
        let right = max(left + 2 * Self.margin, layout.openWidth - Self.margin)
        let height = CGFloat(layout.height)
        return CGRect(
            x: CGFloat(left), y: height * depth.lowerBound,
            width: CGFloat(right - left), height: height * (depth.upperBound - depth.lowerBound))
    }
}
