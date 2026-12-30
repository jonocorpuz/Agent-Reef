import CoreGraphics
import Foundation

/// Draws complete frames of the reef for one window size.
struct ReefRenderer {
    let layout: SceneLayout

    private let backdrop: Backdrop
    private let waves: WaveModel
    /// Drawn in order, so later elements cover earlier ones.
    private let elements: [any SceneElement]
    private var canvas: PixelCanvas

    init(layout: SceneLayout) {
        self.layout = layout
        backdrop = Backdrop(layout: layout)
        waves = WaveModel(layout: layout)
        canvas = PixelCanvas(width: layout.width, height: layout.height)
        elements = [
            LighthouseBeam(layout: layout),
            Fleet(layout: layout),
            Foam(layout: layout),
            SeaSpray(layout: layout),
            Bubbles(layout: layout),
            Seaweed(layout: layout),
        ]
    }

    mutating func frame(at time: Double, agents: [Agent], swimmers: [String: Swimmer], selection: String?) -> CGImage? {
        drawScenery(at: time)
        for agent in agents { draw(agent, swimmers: swimmers, selection: selection, time: time) }
        return canvas.makeImage()
    }

    // MARK: Scenery

    private mutating func drawScenery(at time: Double) {
        let moment = SceneMoment(
            time: time,
            surface: waves.surface(at: time),
            sinceImpact: waves.timeSinceImpact(at: time),
            swellNumber: waves.swellNumber(at: time))
        backdrop.draw(on: &canvas, surface: moment.surface)
        for element in elements { element.draw(on: &canvas, at: moment) }
    }

    // MARK: Creatures

    private mutating func draw(_ agent: Agent, swimmers: [String: Swimmer], selection: String?, time: Double) {
        for subagent in agent.runningSubagents {
            guard let swimmer = swimmers[subagent.id] else { continue }
            let pose = CreaturePose(subagent: subagent, swimmer: swimmer, time: time)
            draw(pose)
            if subagent.id == selection { drawFrame(around: pose) }
        }
        guard let swimmer = swimmers[agent.id] else { return }
        let pose = CreaturePose(agent: agent, swimmer: swimmer, time: time)
        draw(pose)
        StatusBadge.draw(agent.status, beside: pose, on: &canvas, time: time)
    }

    private mutating func draw(_ pose: CreaturePose) {
        canvas.draw(pose.sprite, x: pose.x, y: pose.y, flipped: pose.isFlipped)
    }

    /// Marks a selected subagent, which has no name label to highlight.
    private mutating func drawFrame(around pose: CreaturePose) {
        let color = PixelColor(0xF1E3BF)
        let left = pose.x - 2, top = pose.y - 2
        let width = pose.sprite.width + 4, height = pose.sprite.height + 4
        canvas.fill(x: left, y: top, width: width, color)
        canvas.fill(x: left, y: top + height - 1, width: width, color)
        canvas.fill(x: left, y: top, height: height, color)
        canvas.fill(x: left + width - 1, y: top, height: height, color)
    }
}
