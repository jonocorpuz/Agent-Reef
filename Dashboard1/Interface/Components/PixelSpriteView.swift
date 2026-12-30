import SwiftUI

/// Shows a sprite in the interface, scaled up with hard edges.
struct PixelSpriteView: View {
    let sprite: PixelSprite
    var pixelSize: CGFloat = 2

    var body: some View {
        if let image = sprite.makeImage() {
            Image(decorative: image, scale: 1)
                .resizable()
                .interpolation(.none)
                .frame(width: CGFloat(sprite.width) * pixelSize, height: CGFloat(sprite.height) * pixelSize)
        }
    }
}
