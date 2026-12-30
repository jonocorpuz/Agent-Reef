import Foundation

/// The living part of the seabed: seaweed, with the rocks and corals that stand among it.
///
/// The rocks and corals never move, but some seaweed grows behind them and some in front,
/// so they have to be drawn together, from back to front.
nonisolated struct Garden: SceneElement {
    private enum Plant {
        case ornament(PlacedOrnament)
        case seaweed(PlacedSeaweed)
    }

    private let plants: [Plant]

    init(layout: SceneLayout) {
        let plan = GardenPlan(layout: layout)
        // Distant rocks and corals are already part of the still scenery.
        let distantSeaweed = plan.distantSpots.filter(\.item.isSeaweed)
        plants = (distantSeaweed + plan.nearSpots).map { spot in
            switch spot.item {
            case .ornament(let ornament): .ornament(PlacedOrnament(ornament, at: spot, in: layout))
            case .seaweed(let species): .seaweed(PlacedSeaweed(species, at: spot, in: layout))
            }
        }
    }

    func draw(on canvas: inout PixelCanvas, at moment: SceneMoment) {
        for plant in plants {
            switch plant {
            case .ornament(let ornament): ornament.draw(on: &canvas)
            case .seaweed(let seaweed): seaweed.draw(on: &canvas, at: moment.time)
            }
        }
    }
}
