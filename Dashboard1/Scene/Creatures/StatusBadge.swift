import Foundation

/// Draws the sign beside a creature that shows what its agent is doing.
nonisolated enum StatusBadge {
    static func draw(_ status: AgentStatus, beside pose: CreaturePose, on canvas: inout PixelCanvas, time: Double) {
        switch status {
        case .waiting:
            // Blinks between two colors to catch your eye.
            let sprite = alerts[Int(time * 2) % alerts.count]
            canvas.draw(sprite, x: pose.centerX - sprite.width / 2, y: pose.y - sprite.height - 1)
        case .working:
            drawBubbles(from: pose, on: &canvas, time: time)
        case .idle:
            canvas.draw(snooze, x: pose.centerX - snooze.width / 2, y: pose.y - snooze.height - 1)
        }
    }

    private static let alerts = [0xE0715C, 0xF2B84B].map { color in
        PixelSprite("""
        kkkkkkk
        kccccck
        kcckcck
        kcckcck
        kcckcck
        kccccck
        kcckcck
        kccccck
        kkkkkkk
        """, legend: ["k": .ink, "c": PixelColor(color)])
    }

    private static let snooze = PixelSprite("""
    zzzz
    ..z.
    .z..
    zzzz
    """, legend: ["z": PixelColor(0xA9B8B4)])

    /// Three bubbles that leave the creature's mouth, rise and fade.
    private static func drawBubbles(from pose: CreaturePose, on canvas: inout PixelCanvas, time: Double) {
        let mouth = pose.isFlipped ? pose.x - 1 : pose.x + pose.sprite.width
        let middle = pose.y + pose.sprite.height / 2
        for index in 0..<3 {
            let rise = (time * 0.7 + Double(index) / 3).truncatingRemainder(dividingBy: 1)
            canvas.plot(
                mouth + Int((sin(rise * 9) * 1.25).rounded()), middle - Int(rise * 11),
                PixelColor(0xFFFFFF, opacity: 0.75 * (1 - rise)))
        }
    }
}
