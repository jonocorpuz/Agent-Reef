import SwiftUI

/// The animated reef. Clicking a creature selects its agent.
struct ReefView: NSViewRepresentable {
    let agents: [Agent]
    /// Space on the right covered by the side panel. Creatures stay out of it.
    let coveredWidth: CGFloat
    let selection: String?
    /// False while the window is hidden, which stops the animation.
    let isVisible: Bool
    let onSelect: (String) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.appearsActive) private var isWindowActive

    func makeNSView(context: Context) -> ReefNSView { ReefNSView() }

    func updateNSView(_ view: ReefNSView, context: Context) {
        view.onSelect = onSelect
        view.show(ReefNSView.Content(
            agents: agents, coveredWidth: coveredWidth, selection: selection,
            isStill: reduceMotion, pace: pace))
    }

    /// While you work in another app and no creature is on the move, only slow things are left to
    /// animate, such as waves. Those look fine at a lower frame rate.
    private var pace: FrameClock.Pace {
        guard isVisible, !reduceMotion else { return .stopped }
        let isBusy = agents.contains { $0.status == .working || !$0.runningSubagents.isEmpty }
        return isWindowActive || isBusy ? .lively : .calm
    }
}
