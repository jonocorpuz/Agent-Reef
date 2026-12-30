import Foundation

/// How the lighthouse is put together. Its painter and its beam share this, so the light always
/// comes from the lamp.
nonisolated struct Lighthouse {
    /// The tower's parts from top to bottom, all equally wide.
    let sections: [PixelSprite]
    let left: Int
    let top: Int

    var lampX: Int { left + LighthouseArt.lantern.width / 2 }
    var lampY: Int { top + LighthouseArt.lampRow }

    private static let heightAtNormalScale = 17.0

    init(layout: SceneLayout) {
        let lantern = LighthouseArt.lantern, foot = LighthouseArt.foot
        // The island grows with the window. More stripes keep the tower in proportion to it
        // without stretching any pixels.
        let wallHeight = Self.heightAtNormalScale * layout.scale - Double(lantern.height + foot.height)
        let stripeCount = Int((wallHeight / Double(LighthouseArt.redStripe.height)).rounded())
        let stripes = (0..<max(1, stripeCount)).map { index in
            index.isMultiple(of: 2) ? LighthouseArt.whiteStripe : LighthouseArt.redStripe
        }

        sections = [lantern] + stripes + [foot]
        left = layout.islandX - lantern.width / 2
        let ground = layout.islandGround(under: left..<left + foot.width)
        top = ground - sections.map(\.height).reduce(0, +)
    }
}
