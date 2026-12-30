import SwiftUI

struct StatsPanel: View {
    let history: History
    @State private var hovered: Date?

    var body: some View {
        let today = history.days.last
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                tile("Replies today", compactNumber(today?.replies ?? 0))
                tile("Sessions today", compactNumber(today?.sessions ?? 0))
                tile("Day streak", "\(history.streak)")
            }
            chart
            models
        }
    }

    private func tile(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value).font(.digits(22)).foregroundStyle(Palette.cream)
            Text(title).font(.mono(10)).foregroundStyle(Palette.muted).lineLimit(1).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10).padding(.top, 8).padding(.bottom, 12)
        .pixelBlock()
        .accessibilityElement(children: .combine)
    }

    private var chart: some View {
        let peak = max(history.days.map(\.outputTokens).max() ?? 0, 1)
        let shown = history.days.first { $0.day == hovered }
        let total = history.days.reduce(0) { $0 + $1.outputTokens }
        return VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Tokens written").font(.pixel(17)).foregroundStyle(Palette.cream)
                Text(shown.map { "\($0.day.formatted(.dateTime.month().day())): \(compactNumber($0.outputTokens)) tokens, \($0.replies) \($0.replies == 1 ? "reply" : "replies")" }
                     ?? "\(compactNumber(total)) in the last 14 days")
                    .font(.mono(11)).foregroundStyle(Palette.muted)
            }
            HStack(alignment: .bottom, spacing: 4) {
                ForEach(history.days) { day in
                    // Whole 4-point blocks keep the bars on the pixel grid.
                    let blocks = (Double(day.outputTokens) / Double(peak) * 28).rounded(.up)
                    VStack(spacing: 0) {
                        Spacer(minLength: 0)
                        Rectangle()
                            .fill(day.outputTokens == 0 ? Palette.muted.opacity(0.4) : (hovered == day.day ? Palette.cream : Palette.gold))
                            .frame(height: max(2, blocks * 4))
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                    .onHover { inside in
                        if inside { hovered = day.day } else if hovered == day.day { hovered = nil }
                    }
                    .accessibilityElement()
                    .accessibilityLabel(day.day.formatted(date: .abbreviated, time: .omitted))
                    .accessibilityValue("\(day.outputTokens) tokens")
                }
            }
            .frame(height: 112)
            HStack {
                Text(history.days.first?.day.formatted(.dateTime.month().day()) ?? "")
                Spacer()
                Text("Today")
            }
            .font(.mono(10)).foregroundStyle(Palette.muted)
        }
        .padding(14).pixelBlock()
    }

    private var models: some View {
        let peak = max(history.models.first?.outputTokens ?? 0, 1)
        return VStack(alignment: .leading, spacing: 10) {
            Text("By model, last 14 days").font(.pixel(17)).foregroundStyle(Palette.cream)
            if history.models.isEmpty {
                Text("No replies in this period.").font(.mono(11)).foregroundStyle(Palette.muted)
            }
            ForEach(history.models) { model in
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(modelName(model.model))
                        Spacer()
                        Text(compactNumber(model.outputTokens))
                    }
                    .font(.mono(11)).foregroundStyle(Palette.cream)
                    GeometryReader { geometry in
                        Rectangle().fill(Palette.sea)
                            .frame(width: max(4, geometry.size.width * Double(model.outputTokens) / Double(peak)))
                    }
                    .frame(height: 8).background(Palette.raised)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14).pixelBlock()
    }
}
