import Foundation

/// A creature as drawn in one frame: which drawing to use and where it goes.
nonisolated struct CreaturePose {
    let sprite: PixelSprite
    /// Top left corner, in scene pixels.
    let x: Int
    let y: Int
    let isFlipped: Bool

    var centerX: Int { x + sprite.width / 2 }
    var bottom: Int { y + sprite.height }

    init(agent: Agent, swimmer: Swimmer, time: Double) {
        let isLively = agent.status != .idle
        self.init(
            look: .forAgent(agent.id), swimmer: swimmer, time: time,
            framesPerSecond: isLively ? 4 : 1.2,
            bob: sin(time * (isLively ? 2 : 0.8) + Self.phase(agent.id)) * 1.25)
    }

    init(subagent: Subagent, swimmer: Swimmer, time: Double) {
        let phase = Self.phase(subagent.id)
        self.init(
            look: .forSubagent(subagent.id), swimmer: swimmer, time: time + phase,
            framesPerSecond: 5,
            bob: sin(time * 2.4 + phase))
    }

    private init(look: CreatureLook, swimmer: Swimmer, time: Double, framesPerSecond: Double, bob: Double) {
        sprite = look.frames[Int(time * framesPerSecond) % look.frames.count]
        x = Int((swimmer.position.x - Double(sprite.width) / 2).rounded())
        y = Int((swimmer.position.y + bob - Double(sprite.height) / 2).rounded())
        isFlipped = swimmer.direction < 0
    }

    /// Keeps creatures from moving in step with each other.
    private static func phase(_ id: String) -> Double { Double(id.utf8.last ?? 0) }
}
