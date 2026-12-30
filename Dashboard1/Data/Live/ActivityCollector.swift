import Foundation

/// Pieces together what an agent is doing from its transcript lines, newest first.
/// The first value found for anything is therefore the current one.
nonisolated struct ActivityCollector {
    private static let maximumFiles = 5
    private static let editingTools: Set = ["Edit", "Write", "NotebookEdit"]

    private(set) var activity: AgentActivity
    private let isSubagent: Bool
    private var hasSeenTurn = false

    /// `endedTurn` is what was known before, because the new lines may hold no turn at all.
    init(isSubagent: Bool, endedTurn: Bool) {
        self.isSubagent = isSubagent
        activity = AgentActivity(endedTurn: endedTurn)
    }

    /// A subagent's prompt comes from the start of its transcript instead.
    var isComplete: Bool {
        activity.action != nil && activity.message != nil && (isSubagent || activity.prompt != nil)
    }

    /// The kinds of line that can still add something. User lines only matter for how the last turn ended.
    var usefulKinds: Set<TranscriptLine.Kind> {
        hasSeenTurn ? [.assistant, .lastPrompt] : [.assistant, .lastPrompt, .user]
    }

    mutating func add(_ row: JSONObject) {
        let kind = TranscriptLine.Kind(row)
        if !hasSeenTurn, kind == .user || kind == .assistant {
            hasSeenTurn = true
            activity.endedTurn = Self.endsTurn(row, kind: kind)
        }
        switch kind {
        case .lastPrompt: activity.prompt = activity.prompt ?? row["lastPrompt"] as? String
        case .assistant: addReply(row)
        default: break
        }
    }

    /// Fills the gaps with what was already known from older lines.
    mutating func fillIn(from older: AgentActivity) {
        activity.action = activity.action ?? older.action
        activity.message = activity.message ?? older.message
        activity.prompt = activity.prompt ?? older.prompt
        older.files.forEach { addFile($0) }
    }

    private mutating func addReply(_ row: JSONObject) {
        let belongsToHelper = row["isSidechain"] as? Bool == true
        guard isSubagent || !belongsToHelper,
              let message = row["message"] as? JSONObject,
              let blocks = message["content"] as? [JSONObject] else { return }
        for block in blocks.reversed() {
            if let text = block["text"] as? String, !text.isEmpty {
                activity.message = activity.message ?? text
            }
            if block["type"] as? String == "tool_use", let tool = block["name"] as? String {
                addToolCall(tool, input: block["input"] as? JSONObject ?? [:])
            }
        }
    }

    private mutating func addToolCall(_ tool: String, input: JSONObject) {
        activity.action = activity.action ?? describeTool(tool, input: input)
        // Subagents deliver their report through this tool rather than as a message.
        if tool == "SubagentHandback" {
            activity.message = activity.message ?? input["message"] as? String
        }
        if Self.editingTools.contains(tool), let path = (input["file_path"] ?? input["notebook_path"]) as? String {
            addFile(path)
        }
    }

    private mutating func addFile(_ path: String) {
        guard activity.files.count < Self.maximumFiles, !activity.files.contains(path) else { return }
        activity.files.append(path)
    }

    private static func endsTurn(_ row: JSONObject, kind: TranscriptLine.Kind?) -> Bool {
        let handedReportBack = row["toolEndsTurn"] as? Bool == true
        if handedReportBack { return true }
        let message = row["message"] as? JSONObject
        if kind == .assistant { return message?["stop_reason"] as? String == "end_turn" }
        let blocks = message?["content"] as? [JSONObject] ?? []
        return blocks.contains { ($0["text"] as? String)?.hasPrefix("[Request interrupted") == true }
    }
}
