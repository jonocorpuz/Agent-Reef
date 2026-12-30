import Foundation

/// Calls back when one of a set of processes ends, even one that was killed
/// and so couldn't update its files.
nonisolated final class ProcessExitWatcher {
    private let onExit: @Sendable () -> Void
    private var sources: [pid_t: any DispatchSourceProcess] = [:]

    init(onExit: @escaping @Sendable () -> Void) { self.onExit = onExit }

    /// Watches exactly these processes from now on.
    func watch(_ processes: Set<pid_t>) {
        for (process, source) in sources where !processes.contains(process) {
            source.cancel()
            sources[process] = nil
        }
        for process in processes where sources[process] == nil {
            let source = DispatchSource.makeProcessSource(
                identifier: process, eventMask: .exit, queue: .global(qos: .utility))
            source.setEventHandler(handler: onExit)
            source.activate()
            sources[process] = source
        }
    }
}
