import Foundation

/// Anything that can be placed on the seabed.
nonisolated enum GardenItem {
    /// A rock, coral or small find, which never moves.
    case ornament(Ornament)
    /// A plant that sways.
    case seaweed(SeaweedSpecies)

    var isSeaweed: Bool {
        if case .seaweed = self { return true }
        return false
    }
}
