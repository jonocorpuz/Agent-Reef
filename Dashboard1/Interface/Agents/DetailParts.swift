import SwiftUI

// The parts that agent details and subagent details have in common.

/// Stacks fields and lets their text be selected.
struct DetailStack<Fields: View>: View {
    @ViewBuilder let fields: Fields

    var body: some View {
        VStack(alignment: .leading, spacing: 10) { fields }
            .textSelection(.enabled)
    }
}

struct ActionField: View {
    let action: String?
    /// False once the action is over.
    let isCurrent: Bool

    var body: some View {
        DetailField(title: isCurrent ? "Doing now" : "Last action", text: action, lines: 3)
    }
}

struct MessageField: View {
    let message: String?

    var body: some View {
        DetailField(title: "Latest message", text: message, lines: 8)
    }
}

/// "Started 5 minutes ago", or "Explore, started 5 minutes ago" when there is a kind to name.
struct StartedLine: View {
    let kind: String?
    let date: Date

    var body: some View {
        HStack(spacing: 4) {
            Text(kind.map { "\($0), started" } ?? "Started")
            Text(date, format: .relative(presentation: .named))
        }
        .captionStyle()
    }
}
