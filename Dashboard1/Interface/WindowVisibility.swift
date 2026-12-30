import AppKit
import SwiftUI

extension View {
    /// Tells whether any part of the window can be seen. It can't be while the window is closed,
    /// minimized, on another desktop or completely covered.
    func onWindowVisibilityChange(_ action: @escaping (Bool) -> Void) -> some View {
        background(WindowVisibilityReader(action: action))
    }
}

/// An invisible view that watches the window it is in, because SwiftUI doesn't offer this.
private struct WindowVisibilityReader: NSViewRepresentable {
    let action: (Bool) -> Void

    func makeNSView(context: Context) -> WindowWatcher { WindowWatcher() }

    func updateNSView(_ view: WindowWatcher, context: Context) { view.onChange = action }
}

private final class WindowWatcher: NSView {
    var onChange: ((Bool) -> Void)?

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        let center = NotificationCenter.default
        center.removeObserver(self)
        guard let window else { return }
        center.addObserver(
            self, selector: #selector(report),
            name: NSWindow.didChangeOcclusionStateNotification, object: window)
        // SwiftUI may be in the middle of an update here, during which its state can't be changed.
        Task { report() }
    }

    @objc private func report() {
        guard let window else { return }
        onChange?(window.occlusionState.contains(.visible))
    }
}
