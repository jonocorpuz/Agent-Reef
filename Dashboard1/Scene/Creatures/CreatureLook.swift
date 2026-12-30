import Foundation

/// How one agent's creature appears. The same agent always gets the same look.
nonisolated struct CreatureLook: Sendable {
    let frames: [PixelSprite]

    static func forAgent(_ id: String) -> CreatureLook {
        let hash = hash(id)
        return agents[hash % agents.count][(hash / 7) % coats.count]
    }

    static func forSubagent(_ id: String) -> CreatureLook {
        minnows[(hash(id) / 7) % coats.count]
    }

    // MARK: Coats

    private struct Coat {
        let body: UInt32, shade: UInt32, highlight: UInt32

        var legend: [Character: PixelColor] {
            ["k": .ink, "a": PixelColor(body), "s": PixelColor(shade), "l": PixelColor(highlight), "w": .white]
        }
    }

    private static let coats = [
        Coat(body: 0xF08A4B, shade: 0xC25F35, highlight: 0xFFC27A),
        Coat(body: 0xE58FB0, shade: 0xB9638A, highlight: 0xFFC4D6),
        Coat(body: 0x8FBF6A, shade: 0x5D8C4C, highlight: 0xC9E59A),
        Coat(body: 0xB58BD9, shade: 0x8460AC, highlight: 0xDCC0F2),
        Coat(body: 0x6FA8DC, shade: 0x4577AB, highlight: 0xB0D6F5),
        Coat(body: 0xF0C75E, shade: 0xC2953A, highlight: 0xFFE9A3),
    ]

    // MARK: Prepared looks

    // Every creature in every coat, prepared once. There are few enough to keep them all.
    private static let agents = [
        CreatureArt.fish, CreatureArt.jelly, CreatureArt.turtle, CreatureArt.octopus, CreatureArt.whale,
    ].map(inEveryCoat)
    private static let minnows = inEveryCoat(CreatureArt.minnow)

    private static func inEveryCoat(_ art: [String]) -> [CreatureLook] {
        coats.map { coat in CreatureLook(frames: art.map { PixelSprite($0, legend: coat.legend) }) }
    }

    /// Swift's own hashes change on every launch, so this uses a fixed one (djb2).
    private static func hash(_ id: String) -> Int {
        Int(id.utf8.reduce(UInt32(5381)) { $0 &* 33 &+ UInt32($1) } >> 4)
    }
}
