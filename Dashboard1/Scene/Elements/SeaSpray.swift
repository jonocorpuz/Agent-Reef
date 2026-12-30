import Foundation

/// Drops thrown up when a swell breaks on the cliff, and the water that then runs back down.
nonisolated struct SeaSpray: SceneElement {
    let layout: SceneLayout

    private let bright = PixelColor(0xF7F6E4)
    private let mist = PixelColor(0xA9D2C8, opacity: 0.85)
    private let duration = 2.2
    private let gravity = 34.0

    init(layout: SceneLayout) { self.layout = layout }

    func draw(on canvas: inout PixelCanvas, at moment: SceneMoment) {
        guard moment.sinceImpact < duration else { return }
        for drop in 0..<46 { drawDrop(drop, on: &canvas, at: moment) }
        for trickle in 0..<9 { drawTrickle(trickle, on: &canvas, at: moment) }
    }

    private func drawDrop(_ index: Int, on canvas: inout PixelCanvas, at moment: SceneMoment) {
        func chance(_ salt: Int) -> Double { SceneNoise.random(index + salt, moment.swellNumber) }
        let age = moment.sinceImpact - chance(300) * 0.25
        guard age > 0 else { return }

        let power = 0.75 + 0.25 * SceneNoise.random(999, moment.swellNumber)
        let x = layout.shore + (chance(0) * 17 - 2) * age
        let rise = 2 + (14 + chance(100) * 40) * power * age - gravity * age * age
        guard rise > 0 else { return }

        let size = age < 0.45 && index.isMultiple(of: 3) ? 2 : 1
        canvas.fill(
            x: Int(x), y: layout.waterline - Int(rise), width: size, height: size,
            index.isMultiple(of: 4) ? mist : bright)
    }

    private func drawTrickle(_ index: Int, on canvas: inout PixelCanvas, at moment: SceneMoment) {
        let start = 14 * SceneNoise.random(index + 500, moment.swellNumber)
        let height = start - moment.sinceImpact * 7
        guard height > 0, moment.sinceImpact > 0.2 else { return }
        let inset = 1 + Int(SceneNoise.random(index + 600, moment.swellNumber) * 6)
        canvas.fill(x: Int(layout.shore) - inset, y: layout.waterline - Int(height), height: 2, mist)
    }
}
