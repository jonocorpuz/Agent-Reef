import Foundation

/// The lighthouse on top of the island, with the keeper's cottage beside it.
nonisolated struct LighthousePainter: BackdropPainter {
    let layout: SceneLayout

    /// Columns of grass between the tower and the cottage.
    private let gardenWidth = 2

    init(layout: SceneLayout) { self.layout = layout }

    func paint(on canvas: inout PixelCanvas) {
        let lighthouse = Lighthouse(layout: layout)
        paintCottage(rightOf: lighthouse, on: &canvas)
        paintTower(lighthouse, on: &canvas)
    }

    private func paintTower(_ lighthouse: Lighthouse, on canvas: inout PixelCanvas) {
        var y = lighthouse.top
        for section in lighthouse.sections {
            canvas.draw(section, x: lighthouse.left, y: y)
            y += section.height
        }
    }

    private func paintCottage(rightOf lighthouse: Lighthouse, on canvas: inout PixelCanvas) {
        let cottage = LighthouseArt.cottage
        let x = lighthouse.left + LighthouseArt.foot.width + gardenWidth
        let ground = layout.islandGround(under: x..<x + cottage.width)
        canvas.draw(cottage, x: x, y: ground - cottage.height + 1)   // Its lawn lies in the ground.
    }
}
