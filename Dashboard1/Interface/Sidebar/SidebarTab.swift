import SwiftUI

/// The sidebar's panels. The raw value is the tab's title, and is also what gets saved as the last tab used.
enum SidebarTab: String, CaseIterable {
    case agents = "Agents"
    case stats = "Stats"
    case pastAgents = "Past agents"

    /// Whether the panel is built from past transcripts rather than from what's running now.
    var showsHistory: Bool { self != .agents }

    /// Pressed together with Command.
    var shortcut: KeyEquivalent {
        switch self {
        case .agents: "1"
        case .stats: "2"
        case .pastAgents: "3"
        }
    }
}
