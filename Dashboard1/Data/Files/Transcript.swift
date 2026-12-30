import Foundation

/// An open transcript: one JSON object per line, only ever added to.
/// The file is mapped rather than loaded, so only the parts that are looked at get read from disk.
nonisolated struct Transcript {
    enum Step { case next, stop }

    private static let newline = UInt8(ascii: "\n")

    private let data: Data
    /// Where the last complete line ends. Anything after it is still being written.
    let end: Int

    init?(_ url: URL) {
        guard let data = try? Data(contentsOf: url, options: .mappedIfSafe) else { return nil }
        self.data = data
        end = data.lastIndex(of: Self.newline).map { $0 + 1 } ?? 0
    }

    /// Visits complete lines from `start` to the end of the file.
    func forEachLine(from start: Int = 0, _ visit: (TranscriptLine) -> Step) {
        data.withUnsafeBytes { bytes in
            var lineStart = start
            while lineStart < end {
                let rest = UnsafeRawBufferPointer(rebasing: bytes[lineStart..<end])
                guard let length = rest.offset(of: Self.newline) else { return }
                let line = TranscriptLine(bytes: UnsafeRawBufferPointer(rebasing: rest[..<length]))
                guard autoreleasepool(invoking: { visit(line) }) == .next else { return }
                lineStart += length + 1
            }
        }
    }

    /// Visits complete lines from the end of the file back to `start`,
    /// along with how many bytes have been covered before each one.
    func forEachLineBackwards(downTo start: Int, _ visit: (TranscriptLine, _ covered: Int) -> Step) {
        data.withUnsafeBytes { bytes in
            var lineEnd = end
            while lineEnd > start {
                let content = bytes[start..<(lineEnd - 1)]
                let lineStart = content.lastIndex(of: Self.newline).map { $0 + 1 } ?? start
                let line = TranscriptLine(bytes: UnsafeRawBufferPointer(rebasing: bytes[lineStart..<(lineEnd - 1)]))
                guard autoreleasepool(invoking: { visit(line, end - lineEnd) }) == .next else { return }
                lineEnd = lineStart
            }
        }
    }
}

/// One line of a transcript, as raw bytes. Only valid while its transcript is being visited.
nonisolated struct TranscriptLine {
    /// The kinds of line the app is interested in. There are many others.
    enum Kind: String, CaseIterable {
        case assistant, user
        case title = "ai-title"
        case agentName = "agent-name"
        case lastPrompt = "last-prompt"

        init?(_ row: JSONObject) {
            guard let type = row["type"] as? String else { return nil }
            self.init(rawValue: type)
        }

        /// `"type":"user"`, built once because it is looked for in every line.
        fileprivate var marker: [UInt8] { Self.markers[self]! }
        private static let markers = Dictionary(uniqueKeysWithValues: allCases.map {
            ($0, TranscriptLine.typeKey + Array("\($0.rawValue)\"".utf8))
        })
    }

    private static let typeKey = Array(#""type":""#.utf8)

    fileprivate let bytes: UnsafeRawBufferPointer

    /// Whether parsing this line could turn up one of these kinds.
    ///
    /// Parsing JSON is slow and some lines are megabytes long, so this rules out as much as it can first.
    /// Quotes inside JSON text are escaped, so a match is always a real key. If no object opened before it,
    /// it's the line's own type and the rest needn't be searched. Otherwise it may belong to something nested.
    func mayBe(_ kinds: Set<Kind>) -> Bool {
        guard let firstType = bytes.offset(of: Self.typeKey) else { return false }
        let openingBrace = 1
        let before = bytes[min(openingBrace, firstType)..<firstType]
        if UnsafeRawBufferPointer(rebasing: before).offset(of: UInt8(ascii: "{")) == nil {
            let ownType = bytes[firstType...]
            return kinds.contains { ownType.starts(with: $0.marker) }
        }
        return kinds.contains { bytes.offset(of: $0.marker) != nil }
    }

    func parse() -> JSONObject? {
        guard let start = bytes.baseAddress else { return nil }
        return JSON.parse(Data(
            bytesNoCopy: UnsafeMutableRawPointer(mutating: start), count: bytes.count, deallocator: .none))
    }
}

/// The C library's searches are many times faster than going through a collection byte by byte.
private nonisolated extension UnsafeRawBufferPointer {
    func offset(of byte: UInt8) -> Int? {
        guard let baseAddress, let match = memchr(baseAddress, Int32(byte), count) else { return nil }
        return baseAddress.distance(to: UnsafeRawPointer(match))
    }

    func offset(of pattern: [UInt8]) -> Int? {
        guard let baseAddress, let match = memmem(baseAddress, count, pattern, pattern.count) else { return nil }
        return baseAddress.distance(to: UnsafeRawPointer(match))
    }
}
