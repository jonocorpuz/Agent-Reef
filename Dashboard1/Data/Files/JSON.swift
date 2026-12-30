import Foundation

typealias JSONObject = [String: Any]

nonisolated enum JSON {
    static func parse(_ data: Data) -> JSONObject? {
        try? JSONSerialization.jsonObject(with: data) as? JSONObject
    }

    static func date(_ value: Any?) -> Date? {
        guard let text = value as? String else { return nil }
        return try? Date(text, strategy: Date.ISO8601FormatStyle(includingFractionalSeconds: true))
    }
}

/// Reads the small files that Claude Code rewrites in place, so a read can catch one half-written.
/// The previous version stands in until the next read.
nonisolated struct JSONFileReader {
    private var lastGoodVersion: [URL: JSONObject] = [:]

    mutating func read(_ url: URL) -> JSONObject? {
        guard let data = try? Data(contentsOf: url) else {
            lastGoodVersion[url] = nil
            return nil
        }
        if let object = JSON.parse(data) { lastGoodVersion[url] = object }
        return lastGoodVersion[url]
    }
}
