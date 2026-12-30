import AppKit
import SwiftUI

/// Opens from the menu bar: every running agent at a glance, and a way into the reef.
struct MenuBarPanel: View {
    let store: DashboardStore
    @Environment(\.openWindow) private var openWindow

    private static let width: CGFloat = 320
    /// With more agents than this, the list scrolls instead of growing.
    private static let mostRowsWithoutScrolling = 6
    private static let scrollingListHeight: CGFloat = 420

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            agentList
            buttons
        }
        .padding(14)
        .frame(width: Self.width)
        .background(Palette.panel)
        .preferredColorScheme(.dark)
    }

    @ViewBuilder private var agentList: some View {
        if store.agents.isEmpty {
            Text("No agents running")
                .font(.pixel(15))
                .foregroundStyle(Palette.muted)
                .padding(.bottom, 12)
        } else if store.agents.count > Self.mostRowsWithoutScrolling {
            ScrollView { rows }.frame(height: Self.scrollingListHeight)
        } else {
            rows
        }
    }

    private var rows: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(store.agents) { AgentRow(agent: $0) }
        }
    }

    private var buttons: some View {
        HStack {
            Button("Open reef", action: openReef).buttonStyle(PixelButtonStyle.prominent)
            Spacer()
            Button("Quit") { NSApp.terminate(nil) }.buttonStyle(PixelButtonStyle.standard)
        }
    }

    private func openReef() {
        openWindow(id: WindowID.main)
        NSApp.activate()
    }
}
