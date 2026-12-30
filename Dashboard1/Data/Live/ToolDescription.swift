import Foundation

/// Puts a tool call into a few words, such as "Editing Models.swift".
nonisolated func describeTool(_ tool: String, input: JSONObject) -> String {
    let file = (input["file_path"] as? String).map { ($0 as NSString).lastPathComponent } ?? "a file"
    switch tool {
    case "Bash": return input["description"] as? String ?? "Running a command"
    case "Read": return "Reading \(file)"
    case "Edit", "Write": return "Editing \(file)"
    case "Agent", "Task": return "Subagent: \(input["description"] as? String ?? "working")"
    case "WebSearch": return "Searching: \(input["query"] as? String ?? "the web")"
    case "SubagentHandback": return "Reported back"
    case "AskUserQuestion": return "Asking you a question"
    default:
        // mcp__server__tool_name -> "tool name"
        let shortName = tool.components(separatedBy: "__").last ?? tool
        return "Using \(shortName.replacingOccurrences(of: "_", with: " "))"
    }
}
