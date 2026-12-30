import Foundation

/// What a kind of boat looks like and how it sits on the water.
nonisolated struct BoatModel: Sendable {
    struct Funnel: Sendable {
        /// Columns from the middle of the boat, toward its bow.
        let forward: Int
        /// Rows above the water.
        let height: Int
    }

    /// Seen from the side, with the bow on the right.
    let side: PixelSprite
    /// Seen from the front, shown while the boat turns around. As tall as the side view.
    let front: PixelSprite
    /// Rows the boat rises and sinks with the waves.
    let bobHeight: Double
    let bobSeconds: Double
    /// Where smoke comes out, on boats with an engine.
    var funnel: Funnel?
}

nonisolated extension BoatModel {
    static let sailboat = BoatModel(
        side: BoatArt.sailboatSide, front: BoatArt.sailboatFront, bobHeight: 0.9, bobSeconds: 5)

    /// Sails further away, so the waves move it less.
    static let trawler = BoatModel(
        side: BoatArt.trawlerSide, front: BoatArt.trawlerFront, bobHeight: 0.6, bobSeconds: 3.8,
        funnel: Funnel(forward: -1, height: 7))
}
