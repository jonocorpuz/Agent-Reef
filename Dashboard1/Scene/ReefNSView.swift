import AppKit

/// Shows the reef by handing small finished images to Core Animation, which scales them up on the
/// graphics chip. SwiftUI isn't involved in individual frames, which keeps animation very cheap.
final class ReefNSView: NSView {
    struct Content: Equatable {
        var agents: [Agent] = []
        var coveredWidth: CGFloat = 0
        var selection: String?
        /// True when the system asks for less motion.
        var isStill = false
    }

    var onSelect: ((String) -> Void)?

    private var content = Content()
    private var renderer: ReefRenderer?
    private let simulation = SwimSimulation()
    private let clock = FrameClock()
    private var lastFrame: Date?

    private let sceneLayer = CALayer()
    private let labels = CreatureLabels()
    private let scanlines = CALayer.scanlines()

    init() {
        super.init(frame: .zero)
        wantsLayer = true
        layer?.masksToBounds = true
        sceneLayer.magnificationFilter = .nearest
        sceneLayer.anchorPoint = .zero
        [sceneLayer, labels.layer, scanlines].forEach { layer?.addSublayer($0) }
        clock.onTick = { [weak self] in self?.drawFrame() }
        setAccessibilityElement(false)   // The agent list offers the same information and actions.
    }

    @available(*, unavailable) required init?(coder: NSCoder) { fatalError("Not used from a storyboard") }

    override var isFlipped: Bool { true }

    // MARK: Updates

    func show(_ newContent: Content) {
        guard newContent != content else { return }
        content = newContent
        refresh()
    }

    override func layout() {
        super.layout()
        refresh()
    }

    /// Starts or stops the clock as needed, and draws right away so that changes show at once.
    private func refresh() {
        guard !bounds.isEmpty else { return }
        clock.isRunning = !content.isStill && isOnScreen
        drawFrame()
    }

    // MARK: Drawing

    private func drawFrame() {
        let layout = SceneLayout(size: bounds.size, coveredWidth: content.coveredWidth)
        if renderer?.layout != layout { renderer = ReefRenderer(layout: layout) }

        let now = Date.now
        let time = content.isStill ? WaveModel.period / 2 : now.timeIntervalSinceReferenceDate
        simulation.advance(by: content.isStill ? nil : secondsSinceLastFrame(now), agents: content.agents, layout: layout)
        let image = renderer?.frame(
            at: time, agents: content.agents, swimmers: simulation.swimmers, selection: content.selection)

        CALayer.withoutAnimation {
            sceneLayer.contents = image
            sceneLayer.frame = CGRect(
                x: 0, y: 0,
                width: CGFloat(layout.width) * SceneLayout.pixelSize,
                height: CGFloat(layout.height) * SceneLayout.pixelSize)
            scanlines.frame = bounds
            labels.update(
                agents: content.agents, swimmers: simulation.swimmers, selection: content.selection,
                time: time, contentsScale: window?.backingScaleFactor ?? 2)
        }
    }

    /// Capped, so that creatures don't leap ahead after the animation was paused.
    private func secondsSinceLastFrame(_ now: Date) -> Double {
        defer { lastFrame = now }
        return min(now.timeIntervalSince(lastFrame ?? now), 0.5)
    }

    // MARK: Visibility

    private var isOnScreen: Bool { window?.occlusionState.contains(.visible) ?? false }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        let center = NotificationCenter.default
        center.removeObserver(self)
        if let window {
            center.addObserver(
                self, selector: #selector(visibilityChanged),
                name: NSWindow.didChangeOcclusionStateNotification, object: window)
        }
        refresh()
    }

    @objc private func visibilityChanged() { refresh() }

    // MARK: Clicks

    /// Lets the first click on an inactive window select a creature, as it does for buttons.
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    override func mouseDown(with event: NSEvent) {
        let point = convert(event.locationInWindow, from: nil)
        let scenePoint = CGPoint(x: point.x / SceneLayout.pixelSize, y: point.y / SceneLayout.pixelSize)
        if let id = simulation.swimmer(near: scenePoint) { onSelect?(id) }
    }
}
