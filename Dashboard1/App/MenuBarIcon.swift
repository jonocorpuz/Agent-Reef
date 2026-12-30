import AppKit

enum MenuBarIcon {
    /// A solid fish that macOS tints to match the menu bar. The eye is left open.
    static let image: NSImage = {
        let solid = PixelColor.ink
        let sprite = PixelSprite(CreatureArt.fish[0], legend: ["k": solid, "a": solid, "s": solid, "l": solid])
        let pixelSize = 1.1
        let size = NSSize(width: Double(sprite.width) * pixelSize, height: Double(sprite.height) * pixelSize)
        let image = NSImage(size: size, flipped: false) { rect in
            guard let context = NSGraphicsContext.current?.cgContext, let picture = sprite.makeImage() else { return false }
            context.interpolationQuality = .none
            context.draw(picture, in: rect)
            return true
        }
        image.isTemplate = true
        return image
    }()
}
