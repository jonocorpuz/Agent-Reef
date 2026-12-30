import Foundation

/// The lighthouse's slowly turning light: a faint beam that sweeps past the island, and a soft
/// flare while the lamp faces the viewer.
nonisolated struct LighthouseBeam: SceneElement {
    private let lampX: Int
    private let lampY: Int
    private let length: Double

    private let light = PixelColor(0xFFF8DC)
    private let secondsPerTurn = 8.0

    private let beamOpacity = 0.7
    /// Rows the beam widens to each side, per column.
    private let spread = 0.09
    /// Rows the beam climbs per column when it comes toward the viewer, which makes the turn look round.
    private let tilt = 0.14

    /// How directly the lamp must face the viewer before it flares. 1 is straight on.
    private let flareStart = 0.75
    private let flareRadius = 8.0

    init(layout: SceneLayout) {
        let lighthouse = Lighthouse(layout: layout)
        lampX = lighthouse.lampX
        lampY = lighthouse.lampY
        length = 44 * layout.scale
    }

    func draw(on canvas: inout PixelCanvas, at moment: SceneMoment) {
        let turn = (moment.time / secondsPerTurn).truncatingRemainder(dividingBy: 1)
        let angle = turn * 2 * .pi
        // Seen from above, the lamp points right at angle 0 and toward the viewer a quarter turn later.
        let sideways = cos(angle), towardViewer = sin(angle)
        drawBeam(sideways: sideways, towardViewer: towardViewer, on: &canvas)
        drawFlare(towardViewer: towardViewer, on: &canvas)
    }

    private func drawBeam(sideways: Double, towardViewer: Double, on canvas: inout PixelCanvas) {
        let direction = sideways < 0 ? -1 : 1
        let visibleLength = length * abs(sideways)
        for distance in stride(from: 2, to: visibleLength, by: 1) {
            let x = lampX + direction * Int(distance)
            let middle = lampY - Int((distance * tilt * towardViewer).rounded())
            let halfWidth = Int((distance * spread).rounded())
            let fade = 1 - distance / visibleLength
            let color = light.withOpacity(beamOpacity * fade * abs(sideways))
            for y in middle - halfWidth...middle + halfWidth {
                // Close to the lamp the beam is a solid line, further out a loose checker pattern.
                if halfWidth == 0 || (x + y).isMultiple(of: 2) { canvas.plot(x, y, color) }
            }
        }
    }

    private func drawFlare(towardViewer: Double, on canvas: inout PixelCanvas) {
        let strength = (towardViewer - flareStart) / (1 - flareStart)
        guard strength > 0 else { return }

        let reach = Int(flareRadius)
        for down in -reach...reach {
            for across in -reach...reach {
                let distance = hypot(Double(across), Double(down))
                let fade = max(0, 1 - distance / flareRadius)
                // Four thin rays reach further than the round glow, like light in a camera lens.
                let isRay = across == 0 || down == 0
                let brightness = isRay ? fade : fade * fade
                canvas.plot(lampX + across, lampY + down, light.withOpacity(brightness * strength))
            }
        }
    }
}
