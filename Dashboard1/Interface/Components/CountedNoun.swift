/// A word that depends on how many things it counts.
nonisolated struct CountedNoun {
    let singular: String
    let plural: String

    static let subagent = CountedNoun(singular: "subagent", plural: "subagents")
    static let reply = CountedNoun(singular: "reply", plural: "replies")

    /// Only the word, as in "subagents".
    func word(for count: Int) -> String { count == 1 ? singular : plural }

    /// The number and the word, as in "3 subagents".
    func phrase(for count: Int) -> String { "\(count) \(word(for: count))" }
}
