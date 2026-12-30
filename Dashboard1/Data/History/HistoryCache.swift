import Foundation

/// Keeps the transcript digests between launches, so that old transcripts are read only once.
/// Losing this file does no harm: the next scan simply takes longer.
nonisolated struct HistoryCache {
    private struct Contents: Codable {
        var version: Int
        var digests: [URL: TranscriptDigest]
    }

    /// Raise this whenever a digest's contents or meaning change, so that older caches are ignored.
    private static let version = 1

    private let file = URL.cachesDirectory
        .appending(path: Bundle.main.bundleIdentifier ?? "Claude Reef")
        .appending(path: "history.plist")

    func load() -> [URL: TranscriptDigest] {
        guard let data = try? Data(contentsOf: file),
              let contents = try? PropertyListDecoder().decode(Contents.self, from: data),
              contents.version == Self.version else { return [:] }
        return contents.digests
    }

    func save(_ digests: [URL: TranscriptDigest]) {
        let encoder = PropertyListEncoder()
        encoder.outputFormat = .binary
        guard let data = try? encoder.encode(Contents(version: Self.version, digests: digests)) else { return }
        try? FileManager.default.createDirectory(
            at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try? data.write(to: file, options: .atomic)
    }
}
