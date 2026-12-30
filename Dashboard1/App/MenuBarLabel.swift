import SwiftUI

/// The menu bar item. It is a view of its own so that a change to an agent updates only this,
/// rather than every window and menu that `ClaudeReefApp` describes.
struct MenuBarLabel: View {
    let store: DashboardStore

    var body: some View {
        Image(nsImage: MenuBarIcon.image)
            .accessibilityLabel(
                "Claude Reef, \(store.count(.waiting)) waiting for you, \(store.count(.working)) working")
    }
}
