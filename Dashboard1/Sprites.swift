import AppKit
import SwiftUI

/// Pixel art as text. Each character is one pixel:
/// k outline, a body, s shade, l highlight, w white, . empty
nonisolated struct Sprite: Sendable {
    let rows: [[Character]]
    let width: Int
    let height: Int

    init(_ art: String) {
        rows = art.split(separator: "\n").map(Array.init)
        width = rows.map(\.count).max() ?? 0
        height = rows.count
    }

    func draw(in context: GraphicsContext, at origin: CGPoint, pixel: CGFloat, colors: [Character: Color], flipped: Bool = false) {
        var paths: [Character: Path] = [:]
        for (y, row) in rows.enumerated() {
            for (x, key) in row.enumerated() where key != "." {
                let column = flipped ? width - 1 - x : x
                paths[key, default: Path()].addRect(CGRect(
                    x: origin.x + CGFloat(column) * pixel, y: origin.y + CGFloat(y) * pixel, width: pixel, height: pixel))
            }
        }
        for (key, path) in paths { context.fill(path, with: .color(colors[key] ?? .clear), style: FillStyle(antialiased: false)) }
    }
}

nonisolated enum Minnow {
    /// A subagent's tiny companion fish, facing right.
    static let frames = [Sprite("""
    kk.kkkk.
    kakllllk
    kaaawkak
    kskssssk
    kk.kkkk.
    """), Sprite("""
    ...kkkk.
    .kkllllk
    .kaawkak
    .kkssssk
    ...kkkk.
    """)]
}

nonisolated enum Creature: CaseIterable, Sendable {
    case fish, jelly, turtle, octopus, whale

    /// Two frames each, all facing right.
    var frames: [Sprite] {
        switch self {
        case .fish: Self.fishFrames
        case .jelly: Self.jellyFrames
        case .turtle: Self.turtleFrames
        case .octopus: Self.octopusFrames
        case .whale: Self.whaleFrames
        }
    }

    private static let fishFrames = [Sprite("""
    ......kkkkk.....
    .....ksasakkk...
    kkk.kkllllllakk.
    kaakkllaaaaaaakk
    kaaakaaaaaawkaak
    .kaaaaasaaawkaak
    .kssaaassaaaaaak
    kaskkaaaaaaaakk.
    kskkkksssssskk..
    kkk..kkksskkk...
    .......kkk......
    """), Sprite("""
    ......kkkkk.....
    .....ksasakkk...
    .kk.kkllllllakk.
    .kakkllaaaaaaakk
    .kaakaaaaaawkaak
    ..kaaaasaaawkaak
    ..ksaaassaaaaaak
    .kskkaaaaaaaakk.
    .kkkkksssssskk..
    .kk..kksskkkk...
    ......kkk.......
    """)]

    private static let jellyFrames = [Sprite("""
    ....kkkkk....
    ..kklllaakk..
    .kllllaaaaak.
    .kllaaaaaaak.
    klawkaaawkaak
    kaawkaaawkaak
    kaaaaaaaaaaak
    ksssssssssssk
    .kakkkakkkak.
    .kak.kak.kak.
    .kak.kak.kak.
    ..ksk.ksk.ksk
    ...k...k...k.
    """), Sprite("""
    ....kkkkk....
    ..kklllaakk..
    .kllllaaaaak.
    .kllaaaaaaak.
    klawkaaawkaak
    kaawkaaawkaak
    kaaaaaaaaaaak
    ksssssssssssk
    .kakkkakkkak.
    .kak.kak.kak.
    .kak.kak.kak.
    ksk.ksk.ksk..
    .k...k...k...
    """)]

    private static let turtleFrames = [Sprite("""
    .....kkkkkk.........
    ...kkllllllkk.......
    ..kllssllssllk.kkkk.
    .ksslssllsslsskallak
    .ksssllssllssskawkak
    .kssllssssllsskawkak
    kkkkkkkkkkkkkkkaaaak
    kaaaaaaaaaaaaaaaakk.
    .kksssssssssssskkk..
    ..kaakkkkkaaakk.....
    ..kssk..kaask.......
    ..kkkk.ksskk........
    .......kkkk.........
    """), Sprite("""
    .....kkkkkk.........
    ...kkllllllkk.......
    ..kllssllssllk.kkkk.
    .ksslssllsslsskallak
    .ksssllssllssskawkak
    .kssllssssllsskawkak
    kkkkkkkkkkkkkkkaaaak
    kaaaaaaaaaaaaaaaakk.
    .kksssssssssssskkk..
    ..kaakkkkkkaaakk....
    ...kssk....kaaskk...
    ....kkk.....kssk....
    ............kkkk....
    """)]

    private static let octopusFrames = [Sprite("""
    .....kkkkkk.....
    ...kklllaaakk...
    ..kllllaaaaaak..
    ..kllaaaaaaaak..
    ..klaaaaaaaask..
    ..kaawkaawkask..
    ..kaawkaawkask..
    ...kaaaaaaaak...
    .kkaaaaaaaaaakk.
    kaaaaaaaaaaaaaak
    kaakkaakkaakkaak
    ksskksskksskkssk
    .kk..kk..kk..kk.
    """), Sprite("""
    .....kkkkkk.....
    ...kklllaaakk...
    ..kllllaaaaaak..
    ..kllaaaaaaaak..
    ..klaaaaaaaask..
    ..kaawkaawkask..
    ..kaawkaawkask..
    ...kaaaaaaaak...
    .kkaaaaaaaaaakk.
    .kaaaaaaaaaaaak.
    .kaakaakkaakaak.
    .kssksskksskssk.
    ..kk.kk..kk.kk..
    """)]

    private static let whaleFrames = [Sprite("""
    kk..kk..............
    kakkak...kkkkkkkk...
    kaaaak.kkllllllllkk.
    .kaak.kllllaaaaaaaak
    .kaakkaaaaaaaaaaaaak
    .kaaaaaaaaaaaaaawkak
    .kaaaaaaaaaaaaaakkak
    .ksaaaaaaaaaaaaaaaak
    ..kssaaaaakkwwwwwwwk
    ...kkssskaakwwwwwwk.
    .....kkkkssskkkkkk..
    ........kkkk........
    """), Sprite("""
    ....................
    kkk.kkk..kkkkkkkk...
    kaakaak.kllllllllkk.
    .kaaak.kllllaaaaaaak
    .kaakkkaaaaaaaaaaaak
    .kaaaaaaaaaaaaaawkak
    .kaaaaaaaaaaaaaakkak
    .ksaaaaaaaaaaaaaaaak
    ..kssaaaaakkwwwwwwwk
    ...kksskaakwwwwwwwk.
    .....kkssskkkkkkkk..
    ......kkkk..........
    """)]

    private static let coats: [(body: UInt32, shade: UInt32, light: UInt32)] = [
        (0xF08A4B, 0xC25F35, 0xFFC27A), (0xE58FB0, 0xB9638A, 0xFFC4D6), (0x8FBF6A, 0x5D8C4C, 0xC9E59A),
        (0xB58BD9, 0x8460AC, 0xDCC0F2), (0x6FA8DC, 0x4577AB, 0xB0D6F5), (0xF0C75E, 0xC2953A, 0xFFE9A3),
    ]

    /// The same session always gets the same creature and color.
    static func forAgent(_ id: String) -> (creature: Creature, colors: [Character: Color]) {
        let hash = Int(id.utf8.reduce(UInt32(5381)) { $0 &* 33 &+ UInt32($1) } >> 4)
        let coat = coats[(hash / 7) % coats.count]
        return (allCases[hash % allCases.count], [
            "k": Palette.ink, "a": Color(hex: coat.body), "s": Color(hex: coat.shade), "l": Color(hex: coat.light), "w": .white,
        ])
    }
}

struct MinnowView: View {
    let id: String
    var body: some View {
        let sprite = Minnow.frames[0]
        let colors = Creature.forAgent(id).colors
        Canvas { context, _ in sprite.draw(in: context, at: .zero, pixel: 2, colors: colors) }
            .frame(width: CGFloat(sprite.width) * 2, height: CGFloat(sprite.height) * 2)
            .accessibilityHidden(true)
    }
}

/// A still creature, used as an agent's portrait.
struct CreatureView: View {
    let id: String
    var pixel: CGFloat = 2

    var body: some View {
        let (creature, colors) = Creature.forAgent(id)
        let sprite = creature.frames[0]
        Canvas { context, _ in
            sprite.draw(in: context, at: .zero, pixel: pixel, colors: colors)
        }
        .frame(width: CGFloat(sprite.width) * pixel, height: CGFloat(sprite.height) * pixel)
        .accessibilityHidden(true)
    }
}

enum MenuBarIcon {
    /// A solid fish that macOS tints to match the menu bar.
    static let image: NSImage = {
        let sprite = Creature.fish.frames[0]
        let pixel: CGFloat = 1.1
        let size = NSSize(width: CGFloat(sprite.width) * pixel, height: CGFloat(sprite.height) * pixel)
        let image = NSImage(size: size, flipped: true) { _ in
            NSColor.black.setFill()
            for (y, row) in sprite.rows.enumerated() {
                for (x, key) in row.enumerated() where key != "." && key != "w" {
                    NSRect(x: CGFloat(x) * pixel, y: CGFloat(y) * pixel, width: pixel, height: pixel).fill()
                }
            }
            return true
        }
        image.isTemplate = true
        return image
    }()
}

/// The name as hand-drawn pixels, because the pixel font's "C" reads as an "O".
struct LogoView: View {
    private static let sprite = Sprite("""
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
    """)
    var pixel: CGFloat = 4

    var body: some View {
        Canvas { context, _ in
            Self.sprite.draw(in: context, at: .zero, pixel: pixel, colors: [
                "k": Palette.ink, "l": Palette.cream, "s": Color(hex: 0xD9BE8C),
            ])
        }
        .frame(width: CGFloat(Self.sprite.width) * pixel, height: CGFloat(Self.sprite.height) * pixel)
        .accessibilityElement()
        .accessibilityLabel("Claude Reef")
        .accessibilityAddTraits(.isHeader)
    }
}
