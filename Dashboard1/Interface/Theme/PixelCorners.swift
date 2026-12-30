import SwiftUI

/// A rectangle with one pixel missing from each corner.
nonisolated struct PixelCorners: InsettableShape {
    var notch: CGFloat = 4
    var inset: CGFloat = 0

    func inset(by amount: CGFloat) -> PixelCorners {
        PixelCorners(notch: notch, inset: inset + amount)
    }

    func path(in rect: CGRect) -> Path {
        let outer = rect.insetBy(dx: inset, dy: inset)
        let inner = outer.insetBy(dx: notch, dy: notch)
        return Path { path in
            // Clockwise from the top left, with three points for each corner's step.
            path.addLines([
                CGPoint(x: inner.minX, y: outer.minY), CGPoint(x: inner.maxX, y: outer.minY),
                CGPoint(x: inner.maxX, y: inner.minY), CGPoint(x: outer.maxX, y: inner.minY),
                CGPoint(x: outer.maxX, y: inner.maxY), CGPoint(x: inner.maxX, y: inner.maxY),
                CGPoint(x: inner.maxX, y: outer.maxY), CGPoint(x: inner.minX, y: outer.maxY),
                CGPoint(x: inner.minX, y: inner.maxY), CGPoint(x: outer.minX, y: inner.maxY),
                CGPoint(x: outer.minX, y: inner.minY), CGPoint(x: inner.minX, y: inner.minY),
            ])
            path.closeSubpath()
        }
    }
}
