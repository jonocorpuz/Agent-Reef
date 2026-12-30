import SwiftUI

/// The app's name as hand-drawn pixels, because the pixel font's "C" reads as an "O".
struct LogoView: View {
    private static let sprite = PixelSprite("""
    .kkkkkkkkkkk.................kkkk..........kkkkkkkk................kkkkk
    kklllllkkllk.................kllk..........kllllllkk..............kklllk
    kllkkkllkllkkkkkkkkkkkkkkkkkkkllkkkkkkk....kllkkkllkkkkkkk.kkkkkkkkllkkk
    kllkkkkkkllkkllllkkllkkllkklllllkkllllkk...kllkkkllkkllllkkkllllkklllllk
    kllk.kkkkllkkkkkllkllkkllkllkkllkllkkllk...kllllllkkllkkllkllkkllkkllkkk
    kllk....kllkklllllkllkkllkllkkllkllllllk...kllkllkkkllllllkllllllkkllkkk
    kllk.kkkkllkllkkllkllkkllkllkkllkllkkkkk...kllkkllkkllkkkkkllkkkkkkllk..
    ksskkksskssksskkssksskkssksskkssksskkssk...ksskkkssksskkssksskksskkssk..
    kkssssskksskkssssskkssssskkssssskksssskk...ksskkksskksssskkksssskkkssk..
    kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk...kkkk.kkkkkkkkkkkkkkkkkkkkkk..
    .kkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkkk....kkkk.kkkkkkkkkk.kkkkkk.kkkk..
    """, legend: ["k": .ink, "l": PixelColor(0xF1E3BF), "s": PixelColor(0xD9BE8C)])

    var body: some View {
        PixelSpriteView(sprite: Self.sprite, pixelSize: SceneLayout.pixelSize)
            .accessibilityElement()
            .accessibilityLabel("Claude Reef")
            .accessibilityAddTraits(.isHeader)
    }
}
