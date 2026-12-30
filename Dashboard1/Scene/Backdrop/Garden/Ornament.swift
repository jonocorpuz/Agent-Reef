import Foundation

/// Something on the seabed that never moves: a rock, a coral or a small find.
nonisolated struct Ornament: Sendable {
    // Every coat is prepared once, near and far.
    private let near: [PixelSprite]
    private let distant: [PixelSprite]

    init(_ art: String, coats: [GardenCoat]) {
        near = coats.map { PixelSprite(art, legend: $0.legend) }
        distant = coats.map { PixelSprite(art, legend: $0.distant.legend) }
    }

    /// `variety` runs from 0 to 1 and picks one of the coats.
    func sprite(variety: Double, isDistant: Bool) -> PixelSprite {
        let sprites = isDistant ? distant : near
        return sprites[Int(variety * Double(sprites.count)).clamped(to: 0...sprites.count - 1)]
    }
}

// MARK: Coats

nonisolated private extension GardenCoat {
    static let slate = GardenCoat(light: 0x8E9A92, body: 0x5F7075, shade: 0x43545C, deep: 0x2C3B45)
    static let umber = GardenCoat(light: 0xA08E86, body: 0x74666A, shade: 0x524B55, deep: 0x373641)

    static let coral = GardenCoat(light: 0xF0A083, body: 0xCF6F62, shade: 0x994E57, deep: 0x66394A)
    static let pink = GardenCoat(light: 0xEDB1B4, body: 0xC97F95, shade: 0x935A7B, deep: 0x5F3F5E)
    static let gold = GardenCoat(light: 0xEBCB85, body: 0xC29A58, shade: 0x8D6D48, deep: 0x5C4B40)
    static let purple = GardenCoat(light: 0xBFA3CF, body: 0x8D719F, shade: 0x655280, deep: 0x433B60)

    static let clay = GardenCoat(light: 0xD9A27C, body: 0xAE7259, shade: 0x7F5049, deep: 0x33343C)
    static let pearl = GardenCoat(light: 0xF3E3C6, body: 0xD3B49C, shade: 0x9C7F7C, deep: 0x6B5A62)
}

// MARK: Catalog

nonisolated extension Ornament {
    private static let stone: [GardenCoat] = [.slate, .umber]

    static let boulder = Ornament(OrnamentArt.boulder, coats: stone)
    static let outcrop = Ornament(OrnamentArt.outcrop, coats: stone)
    static let rock = Ornament(OrnamentArt.rock, coats: stone)
    static let pebbles = Ornament(OrnamentArt.pebbles, coats: stone)

    static let branchingCoral = Ornament(OrnamentArt.branchingCoral, coats: [.coral, .pink])
    static let fanCoral = Ornament(OrnamentArt.fanCoral, coats: [.purple, .pink])
    static let brainCoral = Ornament(OrnamentArt.brainCoral, coats: [.gold, .pink])
    static let tubeCoral = Ornament(OrnamentArt.tubeCoral, coats: [.gold, .purple])

    static let starfish = Ornament(OrnamentArt.starfish, coats: [.coral, .gold])
    static let shell = Ornament(OrnamentArt.shell, coats: [.pearl])
    static let amphora = Ornament(OrnamentArt.amphora, coats: [.clay])
}
