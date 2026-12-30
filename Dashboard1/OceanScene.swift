import AppKit
import SwiftUI

/// Remembers where each creature is, so it glides to a new depth when its agent's status changes.
final class OceanMotion {
    struct Swimmer { var position: CGPoint; var direction: CGFloat = 1; var showsLabel = true }

    private(set) var swimmers: [String: Swimmer] = [:]
    private var lastStep: Date?
    private var backdrop: (key: [Int], image: CGImage?)?

    func backdrop(width: Int, height: Int, openWidth: Int) -> CGImage? {
        let key = [width, height, openWidth]
        if let backdrop, backdrop.key == key { return backdrop.image }
        let image = OceanBackdrop.image(width: width, height: height, openWidth: openWidth)
        backdrop = (key, image)
        return image
    }

    func step(to now: Date, agents: [Agent], size: CGSize, openWidth: CGFloat, isStill: Bool) {
        let elapsed = min(now.timeIntervalSince(lastStep ?? now), 0.5)
        lastStep = now
        let left: CGFloat = 112, right = max(left + 80, openWidth - 50)

        let present = Set(agents.flatMap { [$0.id] + $0.runningSubagents.map(\.id) })
        swimmers = swimmers.filter { present.contains($0.key) }
        for status in AgentStatus.allCases {
            let group = agents.filter { $0.status == status }.sorted { $0.id < $1.id }
            if group.isEmpty { continue }
            let depth = depthRange(status)
            let band = size.height * (depth.upperBound - depth.lowerBound)

            // Every creature patrols its own cell, so none of them overlap.
            func grid(_ pitch: CGFloat) -> (rows: Int, columns: Int, cell: CGFloat) {
                let rows = max(1, min(group.count, Int(band / pitch)))
                let columns = (group.count + rows - 1) / rows
                return (rows, columns, (right - left) / CGFloat(columns))
            }
            let roomy = grid(80)
            let showsLabels = roomy.columns == 1 || roomy.cell >= 240
            let (rows, columns, cell) = showsLabels ? roomy : grid(56)
            let margin = min(showsLabels && columns > 1 ? 92 : 40, cell / 2)

            for (index, agent) in group.enumerated() {
                let targetY = size.height * depth.lowerBound + band * (CGFloat(index % rows) + 0.5) / CGFloat(rows)
                let low = left + cell * CGFloat(index / rows) + margin, high = max(low, low + cell - 2 * margin)
                let start = low + (high - low) * CGFloat((Double(index) * 0.618 + 0.4).truncatingRemainder(dividingBy: 1))

                var swimmer = swimmers[agent.id] ?? Swimmer(position: CGPoint(x: start, y: targetY))
                swimmer.showsLabel = showsLabels
                if isStill {
                    swimmer.position = CGPoint(x: start, y: targetY)
                } else {
                    // Outside its cell after a status change: swim over instead of jumping.
                    if swimmer.position.x < low {
                        swimmer.direction = 1
                        swimmer.position.x = min(low, swimmer.position.x + 60 * elapsed)
                    } else if swimmer.position.x > high {
                        swimmer.direction = -1
                        swimmer.position.x = max(high, swimmer.position.x - 60 * elapsed)
                    } else {
                        swimmer.position.x += swimmer.direction * speed(status) * elapsed
                        if swimmer.position.x >= high { swimmer.position.x = high; swimmer.direction = -1 }
                        else if swimmer.position.x <= low { swimmer.position.x = low; swimmer.direction = 1 }
                    }
                    swimmer.position.y += (targetY - swimmer.position.y) * min(1, elapsed * 0.8)
                }
                swimmers[agent.id] = swimmer
                followParent(swimmer, agent.runningSubagents, pull: isStill ? 1 : min(1, elapsed * 1.6))
            }
        }
    }

    /// Subagents trail behind their parent in a loose school, catching up gently when it turns.
    private func followParent(_ parent: Swimmer, _ subagents: [Subagent], pull: CGFloat) {
        for (index, subagent) in subagents.enumerated() {
            let column = CGFloat(index / 3), row = CGFloat(index % 3) - 1
            let target = CGPoint(
                x: parent.position.x - parent.direction * (62 + column * 38 + abs(row) * 10),
                y: parent.position.y + row * 26)
            var minnow = swimmers[subagent.id] ?? Swimmer(position: parent.position)
            minnow.position.x += (target.x - minnow.position.x) * pull
            minnow.position.y += (target.y - minnow.position.y) * pull
            minnow.direction = parent.direction
            swimmers[subagent.id] = minnow
        }
    }

    private func depthRange(_ status: AgentStatus) -> ClosedRange<Double> {
        switch status {
        case .waiting: 0.37...0.46
        case .working: 0.46...0.67
        case .idle: 0.67...0.89
        }
    }

    private func speed(_ status: AgentStatus) -> CGFloat {
        switch status {
        case .waiting: 0
        case .working: 34
        case .idle: 7
        }
    }
}

struct OceanScene: View {
    let agents: [Agent]
    /// Space on the right covered by the panel. Creatures stay out of it.
    let coveredWidth: CGFloat
    @Binding var selection: String?

    @State private var motion = OceanMotion()
    @State private var isVisible = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let pixel: CGFloat = 4

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let openWidth = max(0, size.width - coveredWidth)
            ZStack(alignment: .topLeading) {
                backdrop(size: size, openWidth: openWidth)
                // Ten frames a second gives the stepped, retro motion.
                TimelineView(.animation(minimumInterval: reduceMotion ? 2 : 0.1, paused: !isVisible)) { timeline in
                    let _ = motion.step(to: timeline.date, agents: agents, size: size, openWidth: openWidth, isStill: reduceMotion)
                    let swimmers = motion.swimmers
                    let time = reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate

                    Canvas { context, size in
                        drawScenery(context, size: size, openWidth: openWidth, time: time)
                        // The selected agent goes last so its label is never covered.
                        for agent in agents.filter({ $0.id != selection }) + agents.filter({ $0.id == selection }) {
                            for subagent in agent.runningSubagents {
                                if let minnow = swimmers[subagent.id] { draw(subagent, minnow, in: context, time: time) }
                            }
                            if let swimmer = swimmers[agent.id] { draw(agent, swimmer, in: context, time: time) }
                        }
                    }
                }
                Canvas { context, size in drawScreenEffect(context, size: size) }.allowsHitTesting(false)
            }
            .frame(width: size.width, height: size.height, alignment: .topLeading)
            .clipped()
            .background(WindowVisibility(isVisible: $isVisible))
            .contentShape(Rectangle())
            .onTapGesture { point in
                let nearest = motion.swimmers.min { distance($0.value.position, point) < distance($1.value.position, point) }
                if let nearest, distance(nearest.value.position, point) < 60 { selection = nearest.key }
            }
        }
        .accessibilityHidden(true)   // The agent list offers the same information and actions.
    }

    @ViewBuilder private func backdrop(size: CGSize, openWidth: CGFloat) -> some View {
        // Rounded up so that resizing doesn't repaint the scenery at every step.
        let columns = Int((size.width / pixel / 16).rounded(.up)) * 16
        if let image = motion.backdrop(width: columns, height: Int((size.height / pixel).rounded(.up)), openWidth: Int(openWidth / pixel / 4) * 4) {
            Image(decorative: image, scale: 1).interpolation(.none).resizable()
                .frame(width: CGFloat(image.width) * pixel, height: CGFloat(image.height) * pixel)
        }
    }

    private func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat { hypot(a.x - b.x, a.y - b.y) }

    private func snap(_ value: CGFloat) -> CGFloat { (value / pixel).rounded() * pixel }

    private func fill(_ context: GraphicsContext, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat = 1, _ h: CGFloat = 1, _ color: Color) {
        context.fill(
            Path(CGRect(x: snap(x), y: snap(y), width: w * pixel, height: h * pixel)),
            with: .color(color), style: FillStyle(antialiased: false))
    }

    private func draw(_ agent: Agent, _ swimmer: OceanMotion.Swimmer, in context: GraphicsContext, time: Double) {
        let (creature, colors) = Creature.forAgent(agent.id)
        let isLively = agent.status == .working || agent.status == .waiting
        let frame = Int(time * (isLively ? 4 : 1.2)) % 2
        let sprite = creature.frames[frame]
        let width = CGFloat(sprite.width) * pixel, height = CGFloat(sprite.height) * pixel
        let phase = Double(agent.id.utf8.first ?? 0)
        let bob = sin(time * (isLively ? 2 : 0.8) + phase) * 5
        let center = CGPoint(x: swimmer.position.x, y: swimmer.position.y + bob)
        let origin = CGPoint(x: snap(center.x - width / 2), y: snap(center.y - height / 2))

        sprite.draw(in: context, at: origin, pixel: pixel, colors: colors, flipped: swimmer.direction < 0)

        switch agent.status {
        case .waiting:
            // Blinks to catch your eye
            badge("!", Int(time * 2) % 2 == 0 ? Palette.coral : Palette.gold, above: origin, width: width, in: context)
        case .working:
            for i in 0..<3 {
                let rise = (time * 0.7 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                let nose = swimmer.direction > 0 ? origin.x + width : origin.x - pixel
                fill(context, nose + sin(rise * 9) * 5, center.y - rise * 44, 1, 1, .white.opacity(0.75 * (1 - rise)))
            }
        case .idle:
            badge("z", Palette.muted, above: origin, width: width, in: context, boxed: false)
        }

        let isSelected = selection == agent.id
        guard swimmer.showsLabel || isSelected else { return }
        let name = agent.name.count > 24 ? agent.name.prefix(23) + "…" : agent.name[...]
        let label = context.resolve(Text(name).font(.system(size: 11, weight: .semibold, design: .monospaced)).foregroundStyle(isSelected ? Palette.ink : Palette.cream))
        let labelSize = label.measure(in: CGSize(width: 260, height: 40))
        let labelCenter = CGPoint(x: center.x, y: origin.y + height + 15)
        let box = CGRect(
            x: labelCenter.x - labelSize.width / 2 - 6, y: labelCenter.y - labelSize.height / 2 - 1,
            width: labelSize.width + 12, height: labelSize.height + 2)
        context.fill(Path(box), with: .color(isSelected ? Palette.cream : Palette.ink.opacity(0.72)))
        context.draw(label, at: labelCenter)
    }

    private func draw(_ subagent: Subagent, _ minnow: OceanMotion.Swimmer, in context: GraphicsContext, time: Double) {
        let phase = Double(subagent.id.utf8.last ?? 0)
        let sprite = Minnow.frames[Int(time * 5 + phase) % 2]
        let width = CGFloat(sprite.width) * pixel, height = CGFloat(sprite.height) * pixel
        let y = minnow.position.y + sin(time * 2.4 + phase) * 4
        let origin = CGPoint(x: snap(minnow.position.x - width / 2), y: snap(y - height / 2))
        sprite.draw(in: context, at: origin, pixel: pixel, colors: Creature.forAgent(subagent.id).colors, flipped: minnow.direction < 0)
        if selection == subagent.id {
            context.stroke(
                Path(CGRect(x: origin.x - 6, y: origin.y - 6, width: width + 12, height: height + 12)),
                with: .color(Palette.cream), lineWidth: 2)
        }
    }

    private func badge(_ text: String, _ color: Color, above origin: CGPoint, width: CGFloat, in context: GraphicsContext, boxed: Bool = true) {
        let center = CGPoint(x: origin.x + width / 2, y: origin.y - 14)
        if boxed {
            context.fill(Path(CGRect(x: center.x - 10, y: center.y - 11, width: 20, height: 22)), with: .color(Palette.ink))
            context.fill(Path(CGRect(x: center.x - 8, y: center.y - 9, width: 16, height: 18)), with: .color(color))
        }
        context.draw(Text(text).font(.pixel(17)).foregroundStyle(boxed ? Palette.ink : color), at: center)
    }

    private func drawScenery(_ context: GraphicsContext, size: CGSize, openWidth: CGFloat, time: Double) {
        let line = size.height * OceanBackdrop.horizon

        // Radio mast on the island, blinking while the dashboard is live
        let mast = openWidth * 0.80
        let hill = 44 * OceanBackdrop.scale(height: size.height / pixel)   // island height
        let foot = line - hill + 4
        fill(context, mast, foot - 64, 1, 16, Palette.ink)
        fill(context, mast - 8, foot - 44, 5, 1, Palette.ink)
        fill(context, mast - 4, foot - 56, 3, 1, Palette.ink)
        fill(context, mast, foot - 68, 1, 1, Int(time) % 2 == 0 ? Palette.coral : Palette.gold)

        // Sailboat
        let boat = openWidth * 0.55 + sin(time * 0.05) * 40
        let bob = sin(time * 1.3) * 3
        let keel = line + size.height * (OceanBackdrop.waterline - OceanBackdrop.horizon) * 0.45
        for row in 0..<4 {
            fill(context, boat - 14 + sin(time * 2 + Double(row)) * 4, keel + 4 + CGFloat(row) * 4, CGFloat(8 - row * 2), 1, Palette.ink.opacity(0.22))
        }
        fill(context, boat - 20, keel - 8 + bob, 10, 1, Color(hex: 0x6B4636))
        fill(context, boat - 16, keel - 4 + bob, 8, 1, Color(hex: 0x4A3028))
        fill(context, boat, keel - 40 + bob, 1, 8, Palette.ink)
        for row in 0..<6 { fill(context, boat + 4, keel - 36 + CGFloat(row) * 4 + bob, CGFloat(row / 2 + 1), 1, Palette.cream) }
        for row in 0..<4 { fill(context, boat - CGFloat(row + 1) * 4, keel - 28 + CGFloat(row) * 4 + bob, CGFloat(row + 1), 1, Palette.coral) }

        drawWaterline(context, size: size, time: time)

        // Kelp
        let stalks = max(9, Int(openWidth / 80))
        for i in 0..<stalks {
            let base = openWidth * (0.08 + 0.92 * CGFloat(i) / CGFloat(stalks))
            let tall = 12 + (i * 7) % 13
            let green = Color(hex: i % 2 == 0 ? 0x2F5F56 : 0x3E7462)
            for segment in 0..<tall {
                let sway = sin(time * 0.8 + Double(i) + Double(segment) * 0.28) * Double(segment) * 0.55
                let x = base + sway, y = size.height - 44 - CGFloat(segment) * 4
                fill(context, x, y, 1, 1, green)
                if segment % 3 == 1 { fill(context, x + (segment % 2 == 0 ? 4 : -4), y, 1, 1, green) }
            }
        }

        // Drifting bubbles
        for i in 0..<16 {
            let rise = (time * 0.025 + Double(i) * 0.37).truncatingRemainder(dividingBy: 1)
            let x = openWidth * CGFloat((Double(i) * 0.618).truncatingRemainder(dividingBy: 1)) + sin(rise * 20) * 6
            fill(context, x, size.height - 50 - (size.height * (1 - OceanBackdrop.waterline) - 74) * rise, 1, 1, Palette.cream.opacity(0.35))
        }
    }

    /// The near edge of the water: rolling waves, and a bigger swell that regularly breaks on the rock.
    private func drawWaterline(_ context: GraphicsContext, size: CGSize, time: Double) {
        let rows = Int((size.height / pixel).rounded(.up)), columns = Int((size.width / pixel).rounded(.up))
        let middle = Int(Double(rows) * OceanBackdrop.waterline), cut = middle - OceanBackdrop.waveRoom
        let shore = OceanBackdrop.rockWidth(row: middle, height: rows)

        let period = 6.0
        let sinceImpact = time.truncatingRemainder(dividingBy: period)
        let swell = shore + (period - sinceImpact) * 15   // reaches the rock exactly at impact
        let swellHeight = 5.5 * max(0, 1 - (swell - shore) / 75)
        let surge = 6 * exp(-sinceImpact * 2.2) * cos(sinceImpact * 5)

        var above = Path(), below = Path(), foam = Path(), glow = Path()
        func add(_ path: inout Path, _ x: Int, _ y: Int, _ w: Int = 1, _ h: Int = 1) {
            path.addRect(CGRect(x: CGFloat(x) * pixel, y: CGFloat(y) * pixel, width: CGFloat(w) * pixel, height: CGFloat(h) * pixel))
        }
        var previous: Int?
        for column in Int(shore)..<max(columns, Int(shore) + 1) {
            let x = Double(column)
            var height = 1.1 * sin(x * 0.055 + time * 1.1) + 0.8 * sin(x * 0.13 - time * 1.6) + 0.4 * sin(x * 0.31 + time * 2.3)
            height += swellHeight * exp(-pow((x - swell) / 7, 2))
            if time > 0 { height += surge * exp(-(x - shore) / 6) }
            let top = middle - Int(height.rounded())

            if top > cut { add(&above, column, cut, 1, top - cut) } else if top < cut { add(&below, column, top, 1, cut - top) }
            // Foam covers steps in the wave too, so the line never breaks.
            let reach = max(1, abs((previous ?? top) - top))
            add(&foam, column, min(top, previous ?? top), 1, reach)
            if height > 2.6 { add(&foam, column, top + 1) }
            add(&glow, column, max(top, previous ?? top) + 1, 1, 2)
            previous = top
        }
        let style = FillStyle(antialiased: false)
        context.fill(above, with: .color(Color(hex: OceanBackdrop.nearSurface)), style: style)
        context.fill(below, with: .color(Color(hex: OceanBackdrop.shallows)), style: style)
        context.fill(glow, with: .color(Color(hex: 0x9CCBBE).opacity(0.7)), style: style)
        context.fill(foam, with: .color(Color(hex: 0xF3F4DF)), style: style)

        // Spray thrown up by the impact, a little different each time
        guard time > 0, sinceImpact < 2.2 else { return }
        let wave = Int(time / period) % 1000
        func chance(_ i: Int) -> Double { abs(sin(Double(i * 73 + wave * 131)) * 43758.5).truncatingRemainder(dividingBy: 1) }
        let power = 0.75 + 0.25 * chance(999)
        var spray = Path(), mist = Path()
        for i in 0..<46 {
            let age = sinceImpact - chance(i + 300) * 0.25
            guard age > 0 else { continue }
            let x = shore + (chance(i) * 17 - 2) * age
            let y = Double(middle) - 2 - (14 + chance(i + 100) * 40) * power * age + 34 * age * age
            guard y < Double(middle) else { continue }
            let big = age < 0.45 && i % 3 == 0 ? 2 : 1
            if i % 4 == 0 { add(&mist, Int(x), Int(y), big, big) } else { add(&spray, Int(x), Int(y), big, big) }
        }
        // Water running back down the rock
        for i in 0..<9 {
            let y = Double(middle) - 14 * chance(i + 500) + sinceImpact * 7
            if y < Double(middle), sinceImpact > 0.2 { add(&mist, Int(shore) - 1 - Int(chance(i + 600) * 6), Int(y), 1, 2) }
        }
        context.fill(mist, with: .color(Color(hex: 0xA9D2C8).opacity(0.85)), style: style)
        context.fill(spray, with: .color(Color(hex: 0xF7F6E4)), style: style)
    }

    /// Faint scanlines, like an old monitor.
    private func drawScreenEffect(_ context: GraphicsContext, size: CGSize) {
        var lines = Path()
        for y in stride(from: 0, to: size.height, by: 4) { lines.addRect(CGRect(x: 0, y: y, width: size.width, height: 1)) }
        context.fill(lines, with: .color(.black.opacity(0.07)))
    }
}

/// Reports whether any part of the window is on screen, so the animation can rest when it isn't.
struct WindowVisibility: NSViewRepresentable {
    @Binding var isVisible: Bool

    final class Probe: NSView {
        var onChange: ((Bool) -> Void)?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            NotificationCenter.default.removeObserver(self)
            guard let window else { return }
            NotificationCenter.default.addObserver(
                self, selector: #selector(update), name: NSWindow.didChangeOcclusionStateNotification, object: window)
        }

        @objc private func update() { onChange?(window?.occlusionState.contains(.visible) ?? false) }
    }

    func makeNSView(context: Context) -> Probe {
        let probe = Probe()
        probe.onChange = { isVisible = $0 }
        return probe
    }

    func updateNSView(_ view: Probe, context: Context) {}
}
