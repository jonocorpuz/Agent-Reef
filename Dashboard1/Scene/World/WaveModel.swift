import Foundation

/// The motion of the near water's edge: rolling waves, plus a swell that regularly breaks on the cliff.
nonisolated struct WaveModel: Sendable {
    /// Seconds between two breaking swells.
    static let period = 6.0
    /// The furthest the water moves from its resting row, up or down.
    static let reach = 12

    /// One of several waves that add up to an irregular sea.
    private struct Ripple {
        let height: Double
        /// Radians per column.
        let frequency: Double
        /// Radians per second. Negative ones travel to the right.
        let speed: Double
    }

    private static let ripples = [
        Ripple(height: 1.1, frequency: 0.055, speed: 1.1),
        Ripple(height: 0.8, frequency: 0.13, speed: -1.6),
        Ripple(height: 0.4, frequency: 0.31, speed: 2.3),
    ]

    let layout: SceneLayout

    /// Everything the moving parts of the scene need to know about one point in time.
    func moment(at time: Double) -> SceneMoment {
        SceneMoment(
            time: time,
            surface: surface(at: time),
            sinceImpact: timeSinceImpact(at: time),
            swellNumber: Int(time / Self.period) % 1000)
    }

    /// Seconds since a swell last hit the cliff.
    private func timeSinceImpact(at time: Double) -> Double {
        time.truncatingRemainder(dividingBy: Self.period)
    }

    /// The water's edge at every column, as a row.
    private func surface(at time: Double) -> [Int] {
        let sinceImpact = timeSinceImpact(at: time)
        let swell = Swell(shore: layout.shore, sinceImpact: sinceImpact)
        let surge = Surge(shore: layout.shore, sinceImpact: sinceImpact)

        return (0..<layout.width).map { column in
            let x = Double(column)
            let height = Self.rollingHeight(atColumn: x, time: time) + swell.height(atColumn: x) + surge.height(atColumn: x)
            return (layout.waterline - Int(height.rounded())).clamped(to: 0...layout.height)
        }
    }

    private static func rollingHeight(atColumn x: Double, time: Double) -> Double {
        ripples.reduce(0) { $0 + $1.height * sin(x * $1.frequency + time * $1.speed) }
    }
}

/// The single large wave that rolls toward the cliff, growing as it comes closer.
nonisolated private struct Swell {
    private static let columnsPerSecond = 15.0
    private static let fullHeight = 5.5
    /// Distance from the cliff at which it starts to grow.
    private static let buildUp = 75.0
    private static let halfWidth = 7.0

    private let shore: Double
    private let crest: Double
    private let height: Double

    init(shore: Double, sinceImpact: Double) {
        // Timed to arrive exactly at the next impact.
        let distance = (WaveModel.period - sinceImpact) * Self.columnsPerSecond
        self.shore = shore
        crest = shore + distance
        height = Self.fullHeight * max(0, 1 - distance / Self.buildUp)
    }

    func height(atColumn x: Double) -> Double {
        // Over the cliff face it keeps its full height, so it washes up the rock.
        let fromCrest = (max(x, shore) - crest) / Self.halfWidth
        return height * exp(-fromCrest * fromCrest)
    }
}

/// The water that leaps up at the cliff after an impact, then sloshes until it settles.
nonisolated private struct Surge {
    private static let fullHeight = 6.0
    private static let settling = 2.2
    private static let sloshing = 5.0
    /// Columns from the cliff over which it fades.
    private static let reach = 6.0

    private let shore: Double
    private let height: Double

    init(shore: Double, sinceImpact: Double) {
        self.shore = shore
        height = Self.fullHeight * exp(-sinceImpact * Self.settling) * cos(sinceImpact * Self.sloshing)
    }

    func height(atColumn x: Double) -> Double {
        height * exp(-max(0, x - shore) / Self.reach)
    }
}
