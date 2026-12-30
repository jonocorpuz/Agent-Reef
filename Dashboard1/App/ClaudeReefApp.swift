import SwiftUI

@main struct ClaudeReefApp: App {
    @State private var store = DashboardStore()

    init() { PixelFont.register() }

    var body: some Scene {
        Window("Claude Reef", id: WindowID.main) {
            ContentView(store: store)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1160, height: 780)

        MenuBarExtra {
            MenuBarPanel(store: store)
        } label: {
            Image(nsImage: MenuBarIcon.image).accessibilityLabel(menuBarLabel)
        }
        .menuBarExtraStyle(.window)
    }

    private var menuBarLabel: String {
        "Claude Reef, \(store.count(.waiting)) waiting for you, \(store.count(.working)) working"
    }
}
