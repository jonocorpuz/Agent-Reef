import Foundation

/// Calls back at a slow, retro frame rate while it is running.
final class FrameClock {
    var onTick: (() -> Void)?

    var isRunning = false {
        didSet {
            guard isRunning != oldValue else { return }
            isRunning ? start() : stop()
        }
    }

    private static let framesPerSecond = 10.0
    /// Low Power Mode trades smoothness for battery life.
    private static let lowPowerFramesPerSecond = 5.0

    private var timer: Timer?

    init() {
        NotificationCenter.default.addObserver(
            self, selector: #selector(powerStateChanged),
            name: .NSProcessInfoPowerStateDidChange, object: nil)
    }

    private func start() {
        stop()
        let isSaving = ProcessInfo.processInfo.isLowPowerModeEnabled
        let interval = 1 / (isSaving ? Self.lowPowerFramesPerSecond : Self.framesPerSecond)
        let timer = Timer(timeInterval: interval, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.onTick?() }
        }
        // Leeway lets the system group this with other work instead of waking up just for it.
        timer.tolerance = interval * 0.2
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func stop() {
        timer?.invalidate()
        timer = nil
    }

    // This notification can arrive on any thread.
    @objc nonisolated private func powerStateChanged() {
        Task { @MainActor in
            if isRunning { start() }
        }
    }
}
