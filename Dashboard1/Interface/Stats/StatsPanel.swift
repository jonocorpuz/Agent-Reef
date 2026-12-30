import SwiftUI

/// Today's numbers, the last two weeks and the models used.
struct StatsPanel: View {
    let history: History

    var body: some View {
        VStack(spacing: 8) {
            tiles
            UsageChart(days: history.days)
            ModelUsageList(models: history.models)
        }
    }

    private var tiles: some View {
        let today = history.days.last
        return HStack(spacing: 8) {
            StatTile(title: "Replies today", value: compactNumber(today?.replies ?? 0))
            StatTile(title: "Sessions today", value: compactNumber(today?.sessions ?? 0))
            StatTile(title: "Day streak", value: "\(history.streak)")
        }
    }
}
