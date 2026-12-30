import Foundation

/// A boat's mirror image in the water, squashed flat and broken up by ripples.
nonisolated struct BoatReflection: SceneElement {
    let sprite: PixelSprite
    let isFlipped: Bool
    let left: Int
    let top: Int

    private let water = PixelColor(0x2F6B75)
    private let waterTint = 0.4
    private let opacity = 0.8
    /// Rows of the boat that each row of the reflection skips over.
    private let squash = 2
    /// Every so many rows, a ripple hides the reflection.
    private let rippleSpacing = 3

    init(sprite: PixelSprite, isFlipped: Bool, left: Int, top: Int) {
        self.sprite = sprite
        self.isFlipped = isFlipped
        self.left = left
        self.top = top
    }

    func draw(on canvas: inout PixelCanvas, at moment: SceneMoment) {
        let rows = sprite.height / squash
        for row in 0..<rows where row % rippleSpacing != rippleSpacing - 1 {
            let fade = 1 - Double(row) / Double(rows)
            // Ripples push each row sideways, more so further from the boat.
            let sway = Int((sin(moment.time * 1.4 + Double(row) * 1.7) * min(1.4, Double(row))).rounded())
            drawRow(row, sway: sway, opacity: opacity * fade, on: &canvas, surface: moment.surface)
        }
    }

    private func drawRow(_ row: Int, sway: Int, opacity: Double, on canvas: inout PixelCanvas, surface: [Int]) {
        let source = sprite.height - 1 - row * squash
        let y = top + row
        for column in 0..<sprite.width {
            let color = sprite[isFlipped ? sprite.width - 1 - column : column, source]
            let x = left + column + sway
            // The near waves pass in front of the water that holds the reflection.
            guard color.alpha > 0, surface.indices.contains(x), y < surface[x] else { continue }
            canvas.plot(x, y, color.mixed(with: water, amount: waterTint).withOpacity(opacity))
        }
    }
}
