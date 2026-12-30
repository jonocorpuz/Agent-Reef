import CoreServices
import Foundation

/// Calls back when anything inside some folders changes, at any depth.
/// macOS does the watching, so this costs nothing while nothing happens.
nonisolated final class FolderWatcher {
    private final class Callback: Sendable {
        let run: @Sendable () -> Void
        init(_ run: @escaping @Sendable () -> Void) { self.run = run }
    }

    private let stream: FSEventStreamRef

    /// The first change is reported at once. More that follow within `interval` are reported together.
    /// Returns nil if the system refuses to watch.
    init?(_ folders: [URL], interval: TimeInterval, onChange: @escaping @Sendable () -> Void) {
        let paths = folders.map(Self.realPath) as CFArray
        var context = FSEventStreamContext()
        context.info = Unmanaged.passRetained(Callback(onChange)).toOpaque()
        context.release = { info in info.map { Unmanaged<Callback>.fromOpaque($0).release() } }

        guard let stream = FSEventStreamCreate(
            nil,
            { _, info, _, _, _, _ in info.map { Unmanaged<Callback>.fromOpaque($0).takeUnretainedValue().run() } },
            &context, paths, FSEventStreamEventId(kFSEventStreamEventIdSinceNow), interval,
            FSEventStreamCreateFlags(kFSEventStreamCreateFlagNoDefer))
        else { return nil }
        self.stream = stream

        FSEventStreamSetDispatchQueue(stream, DispatchQueue(label: "FolderWatcher", qos: .utility))
        guard FSEventStreamStart(stream) else { return nil }
    }

    /// Changes are reported by real path, so a path through a symbolic link might never match.
    /// The folder itself may not exist yet, as before Claude Code is first used.
    private static func realPath(of url: URL) -> String {
        guard url.path != "/" else { return "/" }
        if let resolved = realpath(url.path, nil) {
            defer { free(resolved) }
            return String(cString: resolved)
        }
        return (realPath(of: url.deletingLastPathComponent()) as NSString).appendingPathComponent(url.lastPathComponent)
    }

    deinit {
        FSEventStreamStop(stream)
        FSEventStreamInvalidate(stream)
        FSEventStreamRelease(stream)
    }
}
