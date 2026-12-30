import Foundation

/// Everything the history needs from one transcript, up to `offset`.
/// Transcripts only grow, so later scans continue from there.
nonisolated struct TranscriptDigest: Codable {
    struct Reply: Codable {
        var time: Date
        var model: String
        var outputTokens: Int
    }

    /// Stands in for the model when Claude Code wrote the message itself, such as an error.
    private static let placeholderModel = "<synthetic>"
    private static let alwaysUseful: Set<TranscriptLine.Kind> = [.assistant, .title, .agentName, .lastPrompt]

    let fileIdentity: UInt64
    private(set) var offset = 0
    private(set) var folder: String?
    private(set) var title: String?
    private(set) var lastPrompt: String?
    /// By message id.
    private(set) var replies: [String: Reply] = [:]

    init(of file: FileInfo) { fileIdentity = file.identity }

    /// Whether `file` is still the one this was read from, possibly with more added.
    func covers(_ file: FileInfo) -> Bool {
        file.identity == fileIdentity && file.size >= offset
    }

    mutating func readNewLines(of transcript: Transcript) {
        transcript.forEachLine(from: offset) { line in
            if line.mayBe(usefulKinds), let row = line.parse() { add(row) }
            return .next
        }
        offset = max(offset, transcript.end)
    }

    /// The first user line says where the session started. Agents may change folder later.
    private var usefulKinds: Set<TranscriptLine.Kind> {
        folder == nil ? Self.alwaysUseful.union([.user]) : Self.alwaysUseful
    }

    private mutating func add(_ row: JSONObject) {
        switch TranscriptLine.Kind(row) {
        case .title: title = row["aiTitle"] as? String ?? title
        case .agentName: title = row["agentName"] as? String ?? title
        case .lastPrompt: lastPrompt = row["lastPrompt"] as? String ?? lastPrompt
        case .user: folder = folder ?? row["cwd"] as? String
        case .assistant: addReply(row)
        case nil: break
        }
    }

    private mutating func addReply(_ row: JSONObject) {
        guard let message = row["message"] as? JSONObject,
              let id = message["id"] as? String,
              let model = message["model"] as? String, model != Self.placeholderModel,
              let time = JSON.date(row["timestamp"]) else { return }
        folder = folder ?? row["cwd"] as? String
        // One reply spans several lines with the same id. The largest count is the final one.
        let tokens = (message["usage"] as? JSONObject)?["output_tokens"] as? Int ?? 0
        let previous = replies[id]?.outputTokens ?? 0
        replies[id] = Reply(time: time, model: model, outputTokens: max(tokens, previous))
    }
}
