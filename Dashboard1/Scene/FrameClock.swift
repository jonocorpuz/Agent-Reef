import Foundation

/// Calls back at a slow, retro frame rate until it is stopped.
///
/// Every tick makes the whole system work a little, because the window has to be put together
/// again. So the number of ticks is what matters most for battery life.
final class FrameClock {
    enum Pace { case stopped, calm, lively }

    var onTick: (() -> Void)?

    var pace = Pace.stopped {
        didSet { if pace != oldValue { restart() } }
    }

    private static let livelyFramesPerSecond = 10.0
    private static let calmFramesPerSecond = 5.0
    /// The share of a frame by which a tick may be late. This leeway lets the system group it
    /// with other work instead of waking up just for it.
    private static let leeway = 0.2

    private var timer: Timer?

    init() {
        NotificationCenter.default.addObserver(
            self, selector: #selector(powerStateChanged),
            name: .NSProcessInfoPowerStateDidChange, object: nil)
    }

    /// Low Power Mode trades smoothness for battery life.
    private var framesPerSecond: Double? {
        switch pace {
        case .stopped: nil
        case .lively where !ProcessInfo.processInfo.isLowPowerModeEnabled: Self.livelyFramesPerSecond
        case .lively, .calm: Self.calmFramesPerSecond
        }
    }

    private func restart() {
        timer?.invalidate()
        timer = framesPerSecond.map(makeTimer)
    }

    private func makeTimer(framesPerSecond: Double) -> Timer {
        let timer = Timer(timeInterval: 1 / framesPerSecond, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.onTick?() }
        }
        timer.tolerance = timer.timeInterval * Self.leeway
        RunLoop.main.add(timer, forMode: .common)
        return timer
    }

    // This notification can arrive on any thread.
    @objc nonisolated private func powerStateChanged() {
        Task { @MainActor in restart() }
    }
}
