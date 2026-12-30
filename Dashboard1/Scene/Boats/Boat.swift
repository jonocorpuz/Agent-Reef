import Foundation

/// A boat drifting back and forth on its route, with its reflection and, if it has an engine, smoke.
nonisolated struct Boat: SceneElement {
    let model: BoatModel
    let route: BoatRoute

    func draw(on canvas: inout PixelCanvas, at moment: SceneMoment) {
        let position = route.position(at: moment.time)
        let sprite = position.heading == .turning ? model.front : model.side
        let isFlipped = position.heading == .left
        let left = position.x - sprite.width / 2
        let bob = Int((sin(moment.time / model.bobSeconds * 2 * .pi) * model.bobHeight).rounded())

        BoatReflection(sprite: sprite, isFlipped: isFlipped, left: left, top: route.row)
            .draw(on: &canvas, at: moment)
        if let funnel = model.funnel {
            FunnelSmoke(funnel: funnel, route: route).draw(on: &canvas, at: moment)
        }
        canvas.draw(sprite, x: left, y: route.row - sprite.height + bob, flipped: isFlipped)
    }
}
