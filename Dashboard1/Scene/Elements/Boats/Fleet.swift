import Foundation

/// The boats on the open sea. Each has its own stretch of water, so they never meet.
nonisolated struct Fleet: SceneElement {
    private let boats: [Boat]

    /// The share of the open sea, from the left, that belongs to the trawler.
    private static let trawlerShare = 0.55
    /// How far each boat is from the horizon, as a share of the way to the near water's edge.
    private static let trawlerCloseness = 0.2
    private static let sailboatCloseness = 0.55
    /// Columns of open sea per second of a round trip. A wider sea takes longer, not faster boats.
    private static let pace = 1.0

    init(layout: SceneLayout) {
        let sea = layout.openSea
        let border = sea.lowerBound + Int(Double(sea.count) * Self.trawlerShare)
        boats = [
            Self.boat(.trawler, in: sea.lowerBound..<border, closeness: Self.trawlerCloseness, startsLeftward: true, layout),
            Self.boat(.sailboat, in: border..<sea.upperBound, closeness: Self.sailboatCloseness, startsLeftward: false, layout),
        ].compactMap(\.self)
    }

    func draw(on canvas: inout PixelCanvas, at moment: SceneMoment) {
        for boat in boats { boat.draw(on: &canvas, at: moment) }
    }

    /// Returns nil if the window is so narrow that the boat doesn't fit on its water.
    private static func boat(
        _ model: BoatModel, in water: Range<Int>, closeness: Double, startsLeftward: Bool, _ layout: SceneLayout
    ) -> Boat? {
        guard water.count > model.side.width else { return nil }
        let halfLength = model.side.width / 2 + 1
        return Boat(model: model, route: BoatRoute(
            columns: water.lowerBound + halfLength...water.upperBound - halfLength,
            row: layout.horizon + Int(Double(layout.surfaceDepth) * closeness) + 1,
            // Shared by all boats, which keeps them sailing in opposite directions.
            secondsPerRoundTrip: Double(layout.openSea.count) / pace,
            startsLeftward: startsLeftward))
    }
}
