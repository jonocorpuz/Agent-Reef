import CoreGraphics

/// A small picture written as text, where a legend gives each character a color.
/// Characters missing from the legend, such as ".", are see-through.
nonisolated struct PixelSprite: Sendable {
    let width: Int
    let height: Int
    private let pixels: [PixelColor]

    init(_ art: String, legend: [Character: PixelColor]) {
        let rows = art.split(separator: "\n")
        let width = rows.map(\.count).max() ?? 0
        self.width = width
        height = rows.count
        pixels = rows.flatMap { row in
            let colors = row.map { legend[$0] ?? .clear }
            return colors + Array(repeating: .clear, count: width - colors.count)
        }
    }

    subscript(x: Int, y: Int) -> PixelColor { pixels[y * width + x] }

    func makeImage() -> CGImage? {
        var canvas = PixelCanvas(width: width, height: height)
        for y in 0..<height {
            for x in 0..<width { canvas[x, y] = self[x, y] }
        }
        return canvas.makeImage()
    }
}
