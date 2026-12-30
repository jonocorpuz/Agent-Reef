import AppKit
import SwiftUI

@main struct MyApp: App {
    @State private var store = DashboardStore()

    init() { PixelFont.register() }

    var body: some Scene {
        Window("Claude Reef", id: "main") {
            ContentView(store: store)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1160, height: 780)

        MenuBarExtra {
            MenuBarPanel(store: store)
        } label: {
            Image(nsImage: MenuBarIcon.image)
                .accessibilityLabel(
                    "Claude Reef, \(store.count(.waiting)) waiting for you, \(store.count(.working)) working")
        }
        .menuBarExtraStyle(.window)
    }
}
