import Foundation

/// Drops thrown up when a swell breaks on the cliff, and the water that then runs back down.
nonisolated struct SeaSpray: SceneElement {
    let layout: SceneLayout

    private let bright = PixelColor(0xF7F6E4)
    private let mist = PixelColor(0xA9D2C8, opacity: 0.85)
    private let dropCount = 46
    private let trickleCount = 9
    private let duration = 2.2
    /// Rows a drop falls in its first second.
    private let gravity = 34.0

    /// Independent series of random numbers, one for each thing that varies between drops.
    private enum Seed {
        static let sideways = 0, launchSpeed = 100, delay = 300
        static let trickleStart = 500, trickleColumn = 600
        static let swellPower = 999
    }

    func draw(on canvas: inout PixelCanvas, at moment: SceneMoment) {
        guard moment.sinceImpact < duration else { return }
        for drop in 0..<dropCount { drawDrop(drop, on: &canvas, at: moment) }
        for trickle in 0..<trickleCount { drawTrickle(trickle, on: &canvas, at: moment) }
    }

    /// A different value for every swell, so that no two splashes look the same.
    private func chance(_ index: Int, _ seed: Int, _ moment: SceneMoment) -> Double {
        SceneNoise.random(index + seed, moment.swellNumber)
    }

    /// Drops fly up and away from the cliff, then fall back into the sea.
    private func drawDrop(_ index: Int, on canvas: inout PixelCanvas, at moment: SceneMoment) {
        let age = moment.sinceImpact - chance(index, Seed.delay, moment) * 0.25
        guard age > 0 else { return }

        let power = 0.75 + 0.25 * chance(0, Seed.swellPower, moment)
        let launchSpeed = (14 + chance(index, Seed.launchSpeed, moment) * 40) * power
        let rise = 2 + launchSpeed * age - gravity * age * age
        guard rise > 0 else { return }

        let sidewaysSpeed = chance(index, Seed.sideways, moment) * 17 - 2
        let isLarge = age < 0.45 && index.isMultiple(of: 3)
        let size = isLarge ? 2 : 1
        canvas.fill(
            x: Int(layout.shore + sidewaysSpeed * age), y: layout.waterline - Int(rise),
            width: size, height: size,
            index.isMultiple(of: 4) ? mist : bright)
    }

    /// Water that clings to the rock and runs back down.
    private func drawTrickle(_ index: Int, on canvas: inout PixelCanvas, at moment: SceneMoment) {
        let startHeight = 14 * chance(index, Seed.trickleStart, moment)
        let height = startHeight - moment.sinceImpact * 7
        guard height > 0, moment.sinceImpact > 0.2 else { return }

        let inset = 1 + Int(chance(index, Seed.trickleColumn, moment) * 6)
        canvas.fill(x: Int(layout.shore) - inset, y: layout.waterline - Int(height), height: 2, mist)
    }
}
