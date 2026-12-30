import Foundation

/// The short name a subagent was given, from the description beside its transcript.
nonisolated enum SubagentName {
    static func name(in description: JSONObject?) -> String {
        description?["description"] as? String ?? "Subagent"
    }
}
