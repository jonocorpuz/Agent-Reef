import Foundation

/// Decides what grows and lies where on the seabed. The same layout always gives the same plan,
/// so the backdrop and the moving garden can each ask for it and still fit together.
nonisolated struct GardenPlan {
    struct Spot {
        let item: GardenItem
        let column: Int
        /// Rows down from the edge of the sand to its foot.
        let inset: Int
        let isDistant: Bool
        /// A number of its own, for variation between things of the same kind.
        let seed: Int
    }

    let distantSpots: [Spot]
    /// From back to front, so that drawing in order puts closer things on top.
    let nearSpots: [Spot]

    /// Columns between the middles of two clusters, which leaves open sand in between.
    private static let spacing = 38.0...66.0
    /// Under the side panel hardly anything can be seen, so little is placed there.
    private static let coveredSpacing = 3.0
    /// Columns between the first plant and the middle of the first cluster.
    private static let firstClusterReach = 9
    /// Room for leaves that lean toward the cliff.
    private static let cliffMargin = 8

    init(layout: SceneLayout) {
        let firstColumn = layout.cliffReach(in: layout.waterline..<layout.height) + Self.cliffMargin
        var spots: [Spot] = []
        for (index, (cluster, middle)) in Self.clusters(from: firstColumn, in: layout).enumerated() {
            for (position, member) in cluster.members.enumerated() where middle + member.offset >= firstColumn {
                spots.append(Spot(
                    item: member.item,
                    column: middle + member.offset,
                    inset: member.inset,
                    isDistant: member.isDistant,
                    seed: index * 100 + position))
            }
        }
        distantSpots = spots.filter(\.isDistant)
        nearSpots = spots.filter { !$0.isDistant }.sorted { ($0.inset, $0.column) < ($1.inset, $1.column) }
    }

    /// Walks along the seabed in uneven steps and picks a composition at every stop.
    private static func clusters(from start: Int, in layout: SceneLayout) -> [(GardenCluster, middle: Int)] {
        var clusters: [(GardenCluster, middle: Int)] = []
        var middle = Double(start + firstClusterReach)
        while Int(middle) < layout.width {
            let cluster = GardenCluster.all[clusters.count % GardenCluster.all.count]
            clusters.append((cluster, Int(middle)))

            let chance = SceneNoise.random(clusters.count, seed: 41)
            let step = spacing.lowerBound + chance * (spacing.upperBound - spacing.lowerBound)
            middle += Int(middle) < layout.openWidth ? step : step * coveredSpacing
        }
        return clusters
    }
}
