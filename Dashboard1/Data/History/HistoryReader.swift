import Foundation

/// Gathers usage and past sessions from every transcript on this Mac.
actor HistoryReader {
    /// The cache is rewritten whole, so that waits until reading this much again would cost more.
    private static let unsavedBytesLimit = 50_000_000

    private let folder = ClaudeFolder()
    private let cache = HistoryCache()
    private lazy var digests = cache.load()
    private var unsavedBytes = 0
    private var descriptions = JSONFileReader()
    private var subagentNames: [URL: String] = [:]
    private var latest: (day: Date, history: History)?

    /// Reads what was added to the transcripts since last time and adds everything up.
    /// Returns nil if the task was cancelled. What was read until then is kept for next time.
    func history() -> History? {
        let hasNews = readTranscripts()
        saveIfWorthwhile()
        guard !Task.isCancelled else { return nil }

        // Even without news, the days shown move along at midnight.
        let today = DayMath().startOfDay(.now)
        if let latest, !hasNews, latest.day == today { return latest.history }
        let history = HistoryBuilder.history(from: digests, today: today, subagentName: subagentName)
        latest = (today, history)
        return history
    }

    /// Returns whether anything was added or removed since last time.
    private func readTranscripts() -> Bool {
        var hasNews = false
        let transcripts = findTranscripts()
        for url in transcripts {
            guard !Task.isCancelled else { return hasNews }
            if readNewLines(of: url) { hasNews = true }
        }
        let remaining = digests.filter { transcripts.contains($0.key) }
        if remaining.count < digests.count { hasNews = true }
        digests = remaining
        return hasNews
    }

    private func findTranscripts() -> Set<URL> {
        let everything = FileManager.default.enumerator(at: folder.projects, includingPropertiesForKeys: nil)
        return Set((everything?.lazy.compactMap { $0 as? URL } ?? []).filter { $0.pathExtension == "jsonl" })
    }

    private func readNewLines(of url: URL) -> Bool {
        guard let file = FileInfo(url) else { return false }
        let known = digests[url].flatMap { $0.covers(file) ? $0 : nil }
        guard file.size != known?.offset, let transcript = Transcript(url) else { return false }
        var digest = known ?? TranscriptDigest(of: file)
        digest.readNewLines(of: transcript)
        digests[url] = digest
        unsavedBytes += digest.offset - (known?.offset ?? 0)
        return true
    }

    private func saveIfWorthwhile() {
        guard unsavedBytes >= Self.unsavedBytesLimit else { return }
        cache.save(digests)
        unsavedBytes = 0
    }

    private func subagentName(at transcript: URL) -> String {
        if let known = subagentNames[transcript] { return known }
        let description = descriptions.read(ClaudeFolder.description(ofSubagent: transcript))
        let name = SubagentName.name(in: description)
        // Remember it only once complete, because the file may still be being written.
        if description != nil { subagentNames[transcript] = name }
        return name
    }
}
