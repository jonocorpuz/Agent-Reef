import AppKit

enum MenuBarIcon {
    /// Fits the fish to the height of the menu bar's other icons.
    private static let pixelSize = 1.1

    /// A solid fish that macOS tints to match the menu bar. The eye is left open.
    static let image: NSImage = {
        let size = NSSize(width: Double(fish.width) * pixelSize, height: Double(fish.height) * pixelSize)
        let image = NSImage(size: size, flipped: false) { rect in
            guard let context = NSGraphicsContext.current?.cgContext,
                  let picture = fish.makeImage() else { return false }
            context.interpolationQuality = .none
            context.draw(picture, in: rect)
            return true
        }
        image.isTemplate = true
        return image
    }()

    /// Every part in one color except "w", the eye.
    private static let fish = PixelSprite(
        CreatureArt.fish[0], legend: ["k": .ink, "a": .ink, "s": .ink, "l": .ink])
}
