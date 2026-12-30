import Foundation

/// Slow bubbles that drift from the seabed to just under the surface.
nonisolated struct Bubbles: SceneElement {
    let layout: SceneLayout
    var count = 16

    private let color = PixelColor(0xF1E3BF, opacity: 0.35)
    private let risesPerSecond = 0.025

    init(layout: SceneLayout) { self.layout = layout }

    func draw(on canvas: inout PixelCanvas, at moment: SceneMoment) {
        let bottom = layout.height - 13, top = layout.waterline + 6
        for index in 0..<count {
            let progress = (moment.time * risesPerSecond + Double(index) * 0.37).truncatingRemainder(dividingBy: 1)
            let column = Double(layout.openWidth) * (Double(index) * 0.618).truncatingRemainder(dividingBy: 1)
            let wobble = sin(progress * 20) * 1.5
            canvas.plot(Int(column + wobble), bottom - Int(Double(bottom - top) * progress), color)
        }
    }
}
