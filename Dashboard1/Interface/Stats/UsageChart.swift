import SwiftUI

/// Tokens written on each recent day. Pointing at a bar shows that day's numbers.
struct UsageChart: View {
    /// Oldest first, ending today.
    let days: [DayUsage]
    @State private var hovered: Date?

    var body: some View {
        StatsCard(title: "Tokens written", caption: caption) {
            bars
            dateRange
        }
    }

    /// The day being pointed at, or else the total.
    private var caption: String {
        guard let day = days.first(where: { $0.day == hovered }) else {
            let total = days.reduce(0) { $0 + $1.outputTokens }
            return "\(compactNumber(total)) in the last \(History.daysShown) days"
        }
        let replies = CountedNoun.reply.phrase(for: day.replies)
        return "\(day.day.monthAndDay): \(compactNumber(day.outputTokens)) tokens, \(replies)"
    }

    private var bars: some View {
        let peak = days.map(\.outputTokens).max() ?? 0
        return HStack(alignment: .bottom, spacing: 4) {
            ForEach(days) { day in
                UsageBar(day: day, peak: peak, isHovered: hovered == day.day)
                    .onHover { updateHover(over: day.day, isInside: $0) }
            }
        }
        .frame(height: UsageBar.fullHeight)
    }

    private var dateRange: some View {
        HStack {
            Text(days.first?.day.monthAndDay ?? "")
            Spacer()
            Text("Today")
        }
        .captionStyle(size: 10)
    }

    /// The pointer can enter the next bar before it leaves the last one, so only the hovered bar may clear it.
    private func updateHover(over day: Date, isInside: Bool) {
        if isInside {
            hovered = day
        } else if hovered == day {
            hovered = nil
        }
    }
}

private extension Date {
    /// Such as "Dec 17".
    var monthAndDay: String { formatted(.dateTime.month().day()) }
}
