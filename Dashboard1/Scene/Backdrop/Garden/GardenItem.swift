import Foundation

/// Anything that can be placed on the seabed.
nonisolated enum GardenItem {
    /// Painted once, into the still scenery.
    case ornament(Ornament)
    /// Drawn every frame, because it sways.
    case seaweed(SeaweedSpecies)
}
