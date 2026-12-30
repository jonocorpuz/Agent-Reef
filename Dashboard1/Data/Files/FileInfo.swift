import Foundation

/// The few facts about a file that tell whether it needs reading.
/// Asks the system directly, because FileManager also collects a lot that isn't needed here.
nonisolated struct FileInfo {
    let size: Int
    let modified: Date
    let created: Date
    /// Stays the same while a file grows, and changes when another file takes its place.
    let identity: UInt64

    init?(_ url: URL) {
        var info = stat()
        guard stat(url.path, &info) == 0 else { return nil }
        size = Int(info.st_size)
        modified = Date(info.st_mtimespec)
        created = Date(info.st_birthtimespec)
        identity = info.st_ino
    }
}

nonisolated extension FileManager {
    /// The files directly inside a folder, or nothing if it doesn't exist.
    func files(in folder: URL, withExtension pathExtension: String) -> [URL] {
        let contents = try? contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        return (contents ?? []).filter { $0.pathExtension == pathExtension }
    }
}

private nonisolated extension Date {
    init(_ time: timespec) {
        self.init(timeIntervalSince1970: Double(time.tv_sec) + Double(time.tv_nsec) / Double(NSEC_PER_SEC))
    }
}
