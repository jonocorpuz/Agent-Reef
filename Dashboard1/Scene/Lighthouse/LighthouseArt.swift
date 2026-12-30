import Foundation

/// The drawings of the lighthouse and the keeper's cottage, lit by the low sun on their left.
///
/// r roof or red paint, d dark red, h highlight, w white paint, s shaded white, k iron, y lamp,
/// o lit window, g stone, f shaded stone, v grass, . see-through
nonisolated enum LighthouseArt {
    /// The row of the lantern where the lamp shines.
    static let lampRow = 3

    static let lantern = PixelSprite("""
    ...k...
    ..rrd..
    .rrrdd.
    ..kyk..
    ..kyk..
    .kkkkk.
    """, legend: legend)

    static let whiteStripe = PixelSprite("""
    .hwwss.
    .hwwss.
    .hwwss.
    """, legend: legend)

    static let redStripe = PixelSprite("""
    .rrrdd.
    .rrrdd.
    .rrrdd.
    """, legend: legend)

    static let foot = PixelSprite("""
    .hwkss.
    ggggfff
    """, legend: legend)

    static let cottage = PixelSprite("""
    ......k.
    .rrrrrd.
    rrrrrrdd
    .wowows.
    .wwwwws.
    vvvvvvvv
    """, legend: legend)

    private static let legend: [Character: PixelColor] = [
        "r": PixelColor(0xC9574A), "d": PixelColor(0x8E3B44),
        "h": PixelColor(0xFFF6DC), "w": PixelColor(0xEFDDC0), "s": PixelColor(0xA98F94),
        "k": PixelColor(0x3A3240), "y": PixelColor(0xFFD777), "o": PixelColor(0xDE8A3C),
        "g": PixelColor(0x8D7A7C), "f": PixelColor(0x65545F), "v": PixelColor.islandGrass,
    ]
}
