import Foundation

/// The rocks and corals furthest back. Painted before the sand, which then covers their feet.
nonisolated struct DistantGardenPainter: BackdropPainter {
    let layout: SceneLayout

    func paint(on canvas: inout PixelCanvas) {
        for spot in GardenPlan(layout: layout).distantSpots {
            guard case .ornament(let ornament) = spot.item else { continue }
            PlacedOrnament(ornament, at: spot, in: layout).draw(on: &canvas)
        }
    }
}
