import Foundation

/// The motion of the near water's edge: rolling waves, plus a swell that regularly breaks on the cliff.
nonisolated struct WaveModel: Sendable {
    /// Seconds between two breaking swells.
    static let period = 6.0
    /// The furthest the water moves from its resting row, up or down.
    static let reach = 12

    private static let swellSpeed = 15.0
    private static let swellHeight = 5.5
    private static let swellBuildUp = 75.0
    private static let surgeHeight = 6.0

    let layout: SceneLayout

    /// Seconds since a swell last hit the cliff.
    func timeSinceImpact(at time: Double) -> Double {
        time.truncatingRemainder(dividingBy: Self.period)
    }

    /// A different number for every swell, so that no two look the same.
    func swellNumber(at time: Double) -> Int {
        Int(time / Self.period) % 1000
    }

    /// The water's edge at every column.
    func surface(at time: Double) -> [Int] {
        let sinceImpact = timeSinceImpact(at: time)
        let shore = layout.shore
        // Timed to arrive at the cliff exactly at impact.
        let swellX = shore + (Self.period - sinceImpact) * Self.swellSpeed
        let swell = Self.swellHeight * max(0, 1 - (swellX - shore) / Self.swellBuildUp)
        // After impact, the water at the cliff leaps up and sloshes until it settles.
        let surge = Self.surgeHeight * exp(-sinceImpact * 2.2) * cos(sinceImpact * 5)

        return (0..<layout.width).map { column in
            let x = Double(column)
            let rolling = 1.1 * sin(x * 0.055 + time * 1.1)
                + 0.8 * sin(x * 0.13 - time * 1.6)
                + 0.4 * sin(x * 0.31 + time * 2.3)
            // Over the cliff face the swell keeps its full height, so it washes up the rock.
            let fromSwell = max(x, shore) - swellX
            let height = rolling
                + swell * exp(-(fromSwell * fromSwell) / 49)
                + surge * exp(-max(0, x - shore) / 6)
            return (layout.waterline - Int(height.rounded())).clamped(to: 0...layout.height)
        }
    }
}
