import CoreGraphics
import Foundation
import IOSurface

/// A small image in memory that scenery and creatures are drawn into, one pixel at a time.
/// Drawing outside its edges is allowed and ignored.
nonisolated struct PixelCanvas {
    let width: Int
    let height: Int
    private var pixels: [PixelColor]

    init(width: Int, height: Int, fill: PixelColor = .clear) {
        self.width = max(width, 1)
        self.height = max(height, 1)
        pixels = Array(repeating: fill, count: self.width * self.height)
    }

    // MARK: Drawing

    /// Reads or replaces one pixel. Assumes the position is inside the canvas.
    subscript(x: Int, y: Int) -> PixelColor {
        get { pixels[y * width + x] }
        set { pixels[y * width + x] = newValue }
    }

    /// Draws one pixel, blending it if it is see-through.
    mutating func plot(_ x: Int, _ y: Int, _ color: PixelColor) {
        guard x >= 0, x < width, y >= 0, y < height, color.alpha > 0 else { return }
        if color.alpha == 255 {
            self[x, y] = color
        } else {
            self[x, y] = self[x, y].mixed(with: color, amount: Double(color.alpha) / 255)
        }
    }

    mutating func fill(x: Int, y: Int, width: Int = 1, height: Int = 1, _ color: PixelColor) {
        guard width > 0, height > 0 else { return }
        for row in y..<(y + height) {
            for column in x..<(x + width) { plot(column, row, color) }
        }
    }

    /// Draws a sprite with its top left corner at the given position.
    mutating func draw(_ sprite: PixelSprite, x: Int, y: Int, flipped: Bool = false) {
        for row in 0..<sprite.height {
            for column in 0..<sprite.width {
                let source = flipped ? sprite.width - 1 - column : column
                plot(x + column, y + row, sprite[source, row])
            }
        }
    }

    // MARK: Copying

    /// Copies whole rows from a canvas of the same size. Much faster than going pixel by pixel.
    mutating func copyRows(_ rows: Range<Int>, from other: PixelCanvas) {
        let rows = rows.clamped(to: 0..<height)
        guard !rows.isEmpty else { return }
        let range = rows.lowerBound * width..<rows.upperBound * width
        pixels.withUnsafeMutableBufferPointer { target in
            other.pixels.withUnsafeBufferPointer { source in
                _ = UnsafeMutableBufferPointer(rebasing: target[range])
                    .update(fromContentsOf: UnsafeBufferPointer(rebasing: source[range]))
            }
        }
    }

    // MARK: Output

    /// Copies the finished picture into graphics memory of the same size.
    func copy(to surface: IOSurface) {
        surface.lock(options: [], seed: nil)
        defer { surface.unlock(options: [], seed: nil) }

        // Rows in graphics memory can be padded, so they are copied one at a time.
        let rowLength = width * MemoryLayout<PixelColor>.stride
        pixels.withUnsafeBytes { source in
            for row in 0..<height {
                let target = UnsafeMutableRawBufferPointer(
                    start: surface.baseAddress + row * surface.bytesPerRow, count: rowLength)
                target.copyMemory(from: UnsafeRawBufferPointer(rebasing: source[row * rowLength..<(row + 1) * rowLength]))
            }
        }
    }

    /// For single pictures. Frames of an animation are cheaper to show with `PixelScreen`.
    func makeImage() -> CGImage? {
        let data = pixels.withUnsafeBytes { Data($0) }
        guard let provider = CGDataProvider(data: data as CFData),
              let colorSpace = CGColorSpace(name: CGColorSpace.sRGB) else { return nil }
        return CGImage(
            width: width, height: height,
            bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
            space: colorSpace,
            // Read as whole numbers starting with alpha, which matches the memory order of `PixelColor`.
            bitmapInfo: [CGBitmapInfo(rawValue: CGImageAlphaInfo.first.rawValue), .byteOrder32Little],
            provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    }
}
