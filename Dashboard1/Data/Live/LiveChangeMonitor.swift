import Foundation

/// Says when the live agents may have changed, so that nothing runs while nothing happens.
nonisolated final class LiveChangeMonitor {
    /// A status change is what the user is waiting for, so it's passed on quickly.
    private static let statusInterval: TimeInterval = 0.5
    /// Working agents write to their transcripts all the time, so those changes are gathered up.
    private static let transcriptInterval: TimeInterval = 2
    /// Some changes leave no trace in the files, such as a subagent falling silent.
    private static let safetyInterval: TimeInterval = 60
    /// Used if the system can't watch the folders.
    private static let pollingInterval: TimeInterval = 2
    private static let leewayShare = 0.1

    /// Starts with one element, for the first look. Changes that arrive during a look become a single new one.
    let changes: AsyncStream<Void>

    private let watchers: [FolderWatcher?]
    private let exitWatcher: ProcessExitWatcher
    private let timer: any DispatchSourceTimer

    init(folder: ClaudeFolder = ClaudeFolder()) {
        let (changes, signal) = AsyncStream.makeStream(of: Void.self, bufferingPolicy: .bufferingNewest(1))
        let onChange: @Sendable () -> Void = { signal.yield() }
        self.changes = changes
        exitWatcher = ProcessExitWatcher(onExit: onChange)
        watchers = [
            FolderWatcher([folder.sessions, folder.jobs], interval: Self.statusInterval, onChange: onChange),
            FolderWatcher([folder.projects], interval: Self.transcriptInterval, onChange: onChange),
        ]
        let isWatching = !watchers.contains { $0 == nil }
        timer = Self.repeatingTimer(every: isWatching ? Self.safetyInterval : Self.pollingInterval, onChange)
    }

    func watchForExit(of processes: Set<pid_t>) { exitWatcher.watch(processes) }

    private static func repeatingTimer(
        every interval: TimeInterval, _ action: @escaping @Sendable () -> Void
    ) -> any DispatchSourceTimer {
        let timer = DispatchSource.makeTimerSource(queue: .global(qos: .utility))
        // Being allowed to run a little late lets macOS combine this with other work instead of waking up for it.
        let leeway = DispatchTimeInterval.milliseconds(Int(interval * 1000 * leewayShare))
        timer.schedule(deadline: .now(), repeating: interval, leeway: leeway)
        timer.setEventHandler(handler: action)
        timer.activate()
        return timer
    }
}
