import SwiftUI

/// How many tokens each model wrote, most first.
struct ModelUsageList: View {
    let models: [ModelUsage]

    var body: some View {
        let peak = models.first?.outputTokens ?? 0
        StatsCard(title: "By model, last \(History.daysShown) days") {
            if models.isEmpty {
                Text("No replies in this period.").captionStyle()
            }
            ForEach(models) { ModelUsageRow(usage: $0, peak: peak) }
        }
    }
}

private struct ModelUsageRow: View {
    let usage: ModelUsage
    /// The most used model's tokens, which fill the whole width.
    let peak: Int

    private static let barHeight: CGFloat = 8
    /// Keeps a rarely used model visible.
    private static let minimumBarWidth: CGFloat = 4

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(modelName(usage.model))
                Spacer()
                Text(compactNumber(usage.outputTokens))
            }
            .bodyStyle()
            bar
        }
        .accessibilityElement(children: .combine)
    }

    private var bar: some View {
        GeometryReader { geometry in
            Rectangle()
                .fill(Palette.sea)
                .frame(width: max(Self.minimumBarWidth, geometry.size.width * share))
        }
        .frame(height: Self.barHeight)
        .background(Palette.raised)
    }

    private var share: CGFloat {
        CGFloat(usage.outputTokens) / CGFloat(max(peak, 1))
    }
}
