import AppKit
import SwiftUI

struct MenuBarPanel: View {
    let store: DashboardStore
    @Environment(\.openWindow) private var openWindow

    private var rows: some View {
        VStack(alignment: .leading, spacing: 12) { ForEach(store.agents) { AgentRow(agent: $0) } }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if store.agents.isEmpty {
                Text("No agents running").font(.pixel(15)).foregroundStyle(Palette.muted)
            }
            if store.agents.count > 6 {
                ScrollView { rows }.frame(height: 420)
            } else {
                rows
            }
            HStack {
                Button("Open reef") {
                    openWindow(id: "main")
                    NSApp.activate()
                }
                .buttonStyle(PixelButtonStyle(fill: Palette.cream, text: Palette.ink))
                Spacer()
                Button("Quit") { NSApp.terminate(nil) }.buttonStyle(PixelButtonStyle())
            }
        }
        .padding(14)
        .frame(width: 320)
        .background(Palette.panel)
        .preferredColorScheme(.dark)
    }
}
