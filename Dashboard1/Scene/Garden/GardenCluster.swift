import Foundation

/// A small group of plants and stones, composed by hand so that its parts look good together.
nonisolated struct GardenCluster {
    struct Member {
        let item: GardenItem
        /// Columns from the middle of the cluster.
        let offset: Int
        /// Rows down from the edge of the sand. Things further down look closer.
        var inset = 1
        /// Distant things are darker and bluer, and stand behind the others.
        var isDistant = false
    }

    let members: [Member]

    /// Every composition. Neighbors in this list differ, so that walking along it gives a varied reef.
    static let all = [kelpGrove, coralGarden, meadow, mossyRocks, oldWreckage, kelpAndFan, tubeColony]
}

nonisolated private extension GardenCluster {
    static let kelpGrove = GardenCluster(members: [
        Member(item: .seaweed(.ribbonKelp), offset: -11, inset: 0, isDistant: true),
        Member(item: .seaweed(.ribbonKelp), offset: 13, inset: 0, isDistant: true),
        Member(item: .ornament(.rock), offset: 3, inset: 2),
        Member(item: .seaweed(.ribbonKelp), offset: -5, inset: 2),
        Member(item: .seaweed(.ribbonKelp), offset: 6, inset: 1),
        Member(item: .seaweed(.seaGrass), offset: -11, inset: 3),
        Member(item: .seaweed(.redFern), offset: 14, inset: 3),
    ])

    static let coralGarden = GardenCluster(members: [
        Member(item: .ornament(.outcrop), offset: 8, inset: 0, isDistant: true),
        Member(item: .seaweed(.broadleaf), offset: -15, inset: 1),
        Member(item: .ornament(.branchingCoral), offset: -6, inset: 1),
        Member(item: .ornament(.brainCoral), offset: 9, inset: 3),
        Member(item: .seaweed(.seaGrass), offset: 20, inset: 2),
        Member(item: .ornament(.starfish), offset: -2, inset: 8),
    ])

    static let meadow = GardenCluster(members: [
        Member(item: .seaweed(.broadleaf), offset: 5, inset: 0, isDistant: true),
        Member(item: .seaweed(.seaGrass), offset: -9, inset: 1),
        Member(item: .seaweed(.seaGrass), offset: 0, inset: 2),
        Member(item: .seaweed(.broadleaf), offset: 9, inset: 2),
        Member(item: .ornament(.shell), offset: 17, inset: 4),
    ])

    static let mossyRocks = GardenCluster(members: [
        Member(item: .seaweed(.ribbonKelp), offset: 10, inset: 0, isDistant: true),
        Member(item: .ornament(.boulder), offset: 0, inset: 3),
        Member(item: .seaweed(.redFern), offset: -14, inset: 2),
        Member(item: .ornament(.pebbles), offset: 17, inset: 4),
        Member(item: .seaweed(.seaGrass), offset: 11, inset: 4),
    ])

    static let oldWreckage = GardenCluster(members: [
        Member(item: .ornament(.fanCoral), offset: -12, inset: 0, isDistant: true),
        Member(item: .ornament(.amphora), offset: 0, inset: 4),
        Member(item: .seaweed(.seaGrass), offset: -11, inset: 3),
        Member(item: .seaweed(.broadleaf), offset: 13, inset: 1),
    ])

    static let kelpAndFan = GardenCluster(members: [
        Member(item: .seaweed(.ribbonKelp), offset: -13, inset: 0, isDistant: true),
        Member(item: .ornament(.fanCoral), offset: 5, inset: 1),
        Member(item: .seaweed(.ribbonKelp), offset: -7, inset: 1),
        Member(item: .ornament(.rock), offset: -4, inset: 3),
        Member(item: .seaweed(.redFern), offset: 16, inset: 2),
    ])

    static let tubeColony = GardenCluster(members: [
        Member(item: .ornament(.boulder), offset: -7, inset: 0, isDistant: true),
        Member(item: .ornament(.tubeCoral), offset: 0, inset: 2),
        Member(item: .seaweed(.redFern), offset: -11, inset: 1),
        Member(item: .seaweed(.seaGrass), offset: 11, inset: 2),
        Member(item: .ornament(.pebbles), offset: 9, inset: 5),
    ])
}
