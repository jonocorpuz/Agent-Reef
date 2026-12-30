import SwiftUI

/// The animated reef. Clicking a creature selects its agent.
struct ReefView: NSViewRepresentable {
    let agents: [Agent]
    /// Space on the right covered by the side panel. Creatures stay out of it.
    let coveredWidth: CGFloat
    let selection: String?
    let onSelect: (String) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeNSView(context: Context) -> ReefNSView { ReefNSView() }

    func updateNSView(_ view: ReefNSView, context: Context) {
        view.onSelect = onSelect
        view.show(ReefNSView.Content(
            agents: agents, coveredWidth: coveredWidth, selection: selection, isStill: reduceMotion))
    }
}
