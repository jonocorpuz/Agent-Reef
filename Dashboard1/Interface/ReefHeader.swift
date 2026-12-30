import SwiftUI

/// The app's name, and how many agents are in each status.
struct ReefHeader: View {
    let agents: [Agent]

    /// Room for the window's close, minimize and zoom buttons.
    private static let windowButtonsHeight: CGFloat = 16

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            LogoView()
            counts
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Palette.ink.opacity(0.8))
        }
        .padding(.top, Self.windowButtonsHeight)
        .padding(20)
    }

    private var counts: some View {
        HStack(spacing: 14) {
            if agents.isEmpty {
                Text("No agents running").font(.pixel(14)).foregroundStyle(Palette.cream)
            }
            ForEach(presentStatuses, id: \.self) { status in
                let count = count(of: status)
                HeaderCount(status: status, number: "\(count)", label: label(for: status, count: count))
            }
            if runningSubagents > 0 {
                HeaderCount(number: "+ \(runningSubagents)", label: CountedNoun.subagent.word(for: runningSubagents))
            }
        }
    }

    private var presentStatuses: [AgentStatus] {
        AgentStatus.allCases.filter { count(of: $0) > 0 }
    }

    private func count(of status: AgentStatus) -> Int { agents.count { $0.status == status } }

    private var runningSubagents: Int {
        agents.reduce(0) { $0 + $1.runningSubagents.count }
    }

    /// Completes a sentence such as "1 needs you" or "2 need you".
    private func label(for status: AgentStatus, count: Int) -> String {
        status == .waiting && count > 1 ? "need you" : status.label.lowercased()
    }
}

/// A number and what it counts, read out as one.
private struct HeaderCount: View {
    var status: AgentStatus?
    let number: String
    let label: String

    var body: some View {
        HStack(spacing: 6) {
            if let status { StatusSquare(status: status) }
            Text(number).font(.digits(13))
            Text(label).font(.pixel(14))
        }
        .foregroundStyle(Palette.cream)
        .accessibilityElement(children: .combine)
    }
}
