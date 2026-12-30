import Foundation

/// Describes one kind of seaweed. All kinds are drawn the same way; only these numbers and pictures differ.
nonisolated struct SeaweedSpecies: Sendable {
    /// The pictures one frond is stacked from: a foot, a middle that repeats, and a tip.
    struct Anatomy {
        let tip: String
        let middle: String
        let foot: String

        /// Repeats the middle part until the frond is as tall as asked.
        func art(height: Int) -> String {
            let tip = tip.split(separator: "\n")
            let middle = middle.split(separator: "\n")
            let foot = foot.split(separator: "\n")
            let stretch = (0..<max(0, height - tip.count - foot.count)).map { middle[$0 % middle.count] }
            return (tip + stretch + foot).joined(separator: "\n")
        }
    }

    struct Sway {
        /// Columns the tip of a frond moves to each side.
        let reach: Double
        /// Seconds for one swing back and forth.
        let period: Double
        /// How much the frond snakes. 0 bends it as one piece.
        let ripple: Double
    }

    let anatomy: Anatomy
    let coat: GardenCoat
    /// Rows from foot to tip.
    let height: ClosedRange<Int>
    /// How many fronds grow from one spot.
    let fronds: Int
    /// Columns between two neighboring fronds.
    let frondSpacing: Double
    /// Columns the outermost fronds lean away from the middle.
    let spread: Double
    let sway: Sway
}

// MARK: Catalog

nonisolated extension SeaweedSpecies {
    /// Tall stalks with leaves on alternating sides.
    static let ribbonKelp = SeaweedSpecies(
        anatomy: SeaweedArt.ribbonKelp,
        coat: GardenCoat(light: 0xA3AD5C, body: 0x6F8B4B, shade: 0x4A6A45, deep: 0x33503F),
        height: 26...52, fronds: 2, frondSpacing: 5, spread: 2,
        sway: Sway(reach: 3.5, period: 9, ripple: 0.09))

    /// Dense tufts of thin blades.
    static let seaGrass = SeaweedSpecies(
        anatomy: SeaweedArt.seaGrass,
        coat: GardenCoat(light: 0x8FC08A, body: 0x55956F, shade: 0x376F62, deep: 0x2A5552),
        height: 5...13, fronds: 7, frondSpacing: 1.4, spread: 3.5,
        sway: Sway(reach: 1.6, period: 5.5, ripple: 0.08))

    /// A few wide leaves with a pale rib.
    static let broadleaf = SeaweedSpecies(
        anatomy: SeaweedArt.broadleaf,
        coat: GardenCoat(light: 0x93C6A0, body: 0x4B9088, shade: 0x336B70, deep: 0x26505A),
        height: 9...19, fronds: 3, frondSpacing: 3, spread: 4.5,
        sway: Sway(reach: 1.8, period: 7.5, ripple: 0.05))

    /// Feathery red algae.
    static let redFern = SeaweedSpecies(
        anatomy: SeaweedArt.redFern,
        coat: GardenCoat(light: 0xD27C74, body: 0xA44F5C, shade: 0x763C52, deep: 0x522F45),
        height: 10...20, fronds: 3, frondSpacing: 3, spread: 4,
        sway: Sway(reach: 2, period: 6.5, ripple: 0.07))
}
