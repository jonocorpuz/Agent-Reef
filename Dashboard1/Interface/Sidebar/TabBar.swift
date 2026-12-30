import SwiftUI

struct TabBar: View {
    @Binding var selection: SidebarTab

    var body: some View {
        HStack(spacing: 6) {
            ForEach(SidebarTab.allCases, id: \.self) { button(for: $0) }
        }
    }

    private func button(for tab: SidebarTab) -> some View {
        let isSelected = selection == tab
        return Button { selection = tab } label: {
            Text(tab.rawValue).frame(maxWidth: .infinity)
        }
        .buttonStyle(isSelected ? PixelButtonStyle.prominent : .quiet)
        .keyboardShortcut(tab.shortcut, modifiers: .command)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
