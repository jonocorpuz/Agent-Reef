import Foundation

/// The drawings of the boats. Side views have the bow on the right.
///
/// k dark wood or iron, w light cloth or paint, s its shade, c coral cloth or paint, d its shade,
/// h hull, b hull in shade, t trim, y window, . see-through
nonisolated enum BoatArt {
    static let sailboatSide = PixelSprite("""
    ......cck........
    .......ck........
    .......wkc.......
    ......wwkc.......
    ......wwkcc......
    .....wwwkccc.....
    .....wwwkccc.....
    ....wwwskcccd....
    ....wwwskcccd....
    ...wwwsskccccd...
    ...wwwsskcccdd...
    ..kkkkkkk........
    ........k........
    tttttttttttttttt.
    .hhhhhhhhhhhhhh..
    ..bbbbbbbbbbbb...
    """, legend: sailboatColors)

    static let sailboatFront = PixelSprite("""
    ...ck....
    ....k....
    ....kc...
    ...wkc...
    ...wkcc..
    ...wkcc..
    ..wwkcc..
    ..wwkccd.
    ..wwkccd.
    ..wskccd.
    ..wskccd.
    ..kkk....
    ....k....
    .ttttttt.
    ..hhhbb..
    ...hbb...
    """, legend: sailboatColors)

    static let trawlerSide = PixelSprite("""
    ...k.........
    ..sk...cccc..
    .s.k.c.wyyw..
    s..k.k.wwws.t
    t..k.k.wwwstt
    ttttttttttttt
    .hhhhhhhhhhh.
    ..bbbbbbbbb..
    """, legend: trawlerColors)

    static let trawlerFront = PixelSprite("""
    ...k...
    ..ccc..
    ..yky..
    ..www..
    .twwst.
    .htttb.
    .hhhbb.
    ..bbb..
    """, legend: trawlerColors)

    private static let sailboatColors: [Character: PixelColor] = [
        "k": PixelColor(0x4A3028), "w": PixelColor(0xFBEFD2), "s": PixelColor(0xD9BFA8),
        "c": PixelColor(0xE0715C), "d": PixelColor(0xB4524E),
        "t": PixelColor(0xF1E3BF), "h": PixelColor(0x8A5A41), "b": PixelColor(0x553629),
    ]

    /// Paler than the sailboat, because of the haze at that distance.
    private static let trawlerColors: [Character: PixelColor] = [
        "k": PixelColor(0x5B4A5A), "w": PixelColor(0xF0E0C2), "s": PixelColor(0xC4AB9F),
        "c": PixelColor(0xB9605A), "y": PixelColor(0x54707C),
        "t": PixelColor(0xD9CDAE), "h": PixelColor(0x3F6C78), "b": PixelColor(0x35505F),
    ]
}
