import SwiftUI

/// One day of the usage chart, built from whole blocks so that it stays on the pixel grid.
struct UsageBar: View {
    let day: DayUsage
    /// The busiest day's tokens, which fill the whole height.
    let peak: Int
    let isHovered: Bool

    static let fullHeight = blockSize * blocksPerBar
    private static let blockSize: CGFloat = 4
    private static let blocksPerBar: CGFloat = 28
    /// Days without activity still show a thin line.
    private static let emptyHeight: CGFloat = 2

    var body: some View {
        Rectangle()
            .fill(color)
            .frame(height: height)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
            .contentShape(Rectangle())
            .accessibilityElement()
            .accessibilityLabel(day.day.formatted(date: .abbreviated, time: .omitted))
            .accessibilityValue("\(day.outputTokens) tokens")
    }

    private var isEmpty: Bool { day.outputTokens == 0 }

    private var color: Color {
        if isEmpty { return Palette.muted.opacity(0.4) }
        return isHovered ? Palette.cream : Palette.gold
    }

    private var height: CGFloat {
        guard !isEmpty else { return Self.emptyHeight }
        let share = CGFloat(day.outputTokens) / CGFloat(peak)
        return (share * Self.blocksPerBar).rounded(.up) * Self.blockSize
    }
}
