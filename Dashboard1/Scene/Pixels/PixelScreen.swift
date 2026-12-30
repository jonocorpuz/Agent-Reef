import AppKit
import IOSurface

/// Shows a pixel canvas as a layer, scaled up with hard edges.
///
/// Finished frames are copied into memory that the graphics chip reads directly. Handing over
/// ordinary images instead makes Core Animation convert every single one to the screen's colors
/// on the processor, which takes several times longer than drawing the frame.
final class PixelScreen {
    let layer = CALayer()

    /// Frames take turns, so that a new one is never written over the one being shown.
    private static let frameCount = 3
    private var frames: [IOSurface] = []
    private var nextFrame = 0

    init() {
        layer.magnificationFilter = .nearest
        layer.anchorPoint = .zero
        layer.isOpaque = true
    }

    /// Each canvas pixel becomes a square with sides of `pixelSize` points. The canvas must be free of see-through pixels.
    func show(_ canvas: PixelCanvas, pixelSize: CGFloat) {
        if frames.first?.width != canvas.width || frames.first?.height != canvas.height {
            makeFrames(width: canvas.width, height: canvas.height)
        }
        guard !frames.isEmpty else { return }

        let frame = frames[nextFrame]
        nextFrame = (nextFrame + 1) % frames.count
        canvas.copy(to: frame)
        layer.contents = frame
        layer.frame = CGRect(
            x: 0, y: 0, width: CGFloat(canvas.width) * pixelSize, height: CGFloat(canvas.height) * pixelSize)
    }

    private func makeFrames(width: Int, height: Int) {
        frames = (0..<Self.frameCount).compactMap { _ in Self.makeFrame(width: width, height: height) }
        nextFrame = 0
    }

    private static func makeFrame(width: Int, height: Int) -> IOSurface? {
        let frame = IOSurface(properties: [
            .width: width,
            .height: height,
            .bytesPerElement: MemoryLayout<PixelColor>.size,
            .pixelFormat: kCVPixelFormatType_32BGRA,
        ])
        // Without a color space, colors would come out too strong on wide-color screens.
        if let frame, let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)?.copyPropertyList() {
            IOSurfaceSetValue(frame, kIOSurfaceColorSpace, colorSpace)
        }
        return frame
    }
}
