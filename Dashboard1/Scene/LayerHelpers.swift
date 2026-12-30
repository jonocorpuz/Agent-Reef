import AppKit
import SwiftUI

extension CALayer {
    /// Core Animation fades every change by default. The reef moves in deliberate steps instead.
    static func withoutAnimation(_ changes: () -> Void) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        changes()
        CATransaction.commit()
    }

    /// Faint lines across the picture, like an old monitor. A tiny repeating tile, so it costs almost nothing.
    static func scanlines() -> CALayer {
        let spacing = SceneLayout.pixelSize
        let tile = NSImage(size: NSSize(width: spacing, height: spacing), flipped: false) { _ in
            NSColor.black.withAlphaComponent(0.07).setFill()
            NSRect(x: 0, y: spacing - 1, width: spacing, height: 1).fill()
            return true
        }
        let layer = CALayer()
        layer.backgroundColor = NSColor(patternImage: tile).cgColor
        return layer
    }
}
