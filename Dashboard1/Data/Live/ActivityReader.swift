import Foundation

/// Follows the ends of transcripts. Each time it reads only what was added,
/// and keeps older values that the new lines don't replace.
nonisolated struct ActivityReader {
    private struct Progress {
        var offset = 0
        var activity = AgentActivity()
    }

    /// Edited files are gathered from at least this much of a transcript, even once all else is known.
    private static let minimumBytes = 512_000

    private var progress: [URL: Progress] = [:]

    mutating func activity(in url: URL, isSubagent: Bool = false) -> AgentActivity {
        guard let size = FileInfo(url)?.size else { return AgentActivity() }
        var known = progress[url] ?? Progress()
        let wasReplaced = size < known.offset
        if wasReplaced { known = Progress() }
        guard size > known.offset, let transcript = Transcript(url), transcript.end > known.offset else {
            return known.activity
        }

        let activity = Self.readBack(transcript, since: known, isSubagent: isSubagent)
        progress[url] = Progress(offset: transcript.end, activity: activity)
        return activity
    }

    private static func readBack(_ transcript: Transcript, since known: Progress, isSubagent: Bool) -> AgentActivity {
        var collector = ActivityCollector(isSubagent: isSubagent, endedTurn: known.activity.endedTurn)
        transcript.forEachLineBackwards(downTo: known.offset) { line, covered in
            if collector.isComplete, covered >= minimumBytes { return .stop }
            if line.mayBe(collector.usefulKinds), let row = line.parse() { collector.add(row) }
            return .next
        }
        collector.fillIn(from: known.activity)
        return collector.activity
    }
}
