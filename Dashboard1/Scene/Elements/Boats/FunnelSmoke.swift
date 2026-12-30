import Foundation

/// A thin trail of smoke puffs that rise from a boat's funnel, spread out and fade.
nonisolated struct FunnelSmoke: SceneElement {
    let funnel: BoatModel.Funnel
    let route: BoatRoute

    private let smoke = PixelColor(0x7A6473)
    private let puffCount = 7
    private let lifetime = 6.0
    private let risePerSecond = 1.7
    /// Columns per second. The breeze always blows the same way, whichever way the boat goes.
    private let breeze = 1.0
    private let opacity = 0.7

    init(funnel: BoatModel.Funnel, route: BoatRoute) {
        self.funnel = funnel
        self.route = route
    }

    func draw(on canvas: inout PixelCanvas, at moment: SceneMoment) {
        for puff in 0..<puffCount {
            let progress = (moment.time / lifetime + Double(puff) / Double(puffCount))
                .truncatingRemainder(dividingBy: 1)
            drawPuff(age: progress * lifetime, progress: progress, on: &canvas, at: moment)
        }
    }

    private func drawPuff(age: Double, progress: Double, on canvas: inout PixelCanvas, at moment: SceneMoment) {
        // A puff starts where the funnel was back then, so it stays behind as the boat moves on.
        let start = funnelColumn(at: moment.time - age)
        let size = progress > 0.3 ? 2 : 1
        canvas.fill(
            x: start + Int(age * breeze), y: route.row - funnel.height - Int(age * risePerSecond),
            width: size, height: size, smoke.withOpacity(opacity * (1 - progress)))
    }

    private func funnelColumn(at time: Double) -> Int {
        let boat = route.position(at: time)
        switch boat.heading {
        case .left: return boat.x - funnel.forward
        case .right: return boat.x + funnel.forward
        case .turning: return boat.x
        }
    }
}
