import SwiftUI

/// The interface's colors, taken from the ones the scene is drawn with.
nonisolated enum Palette {
    static let ink = Color(PixelColor.ink)
    static let panel = Color(PixelColor.panel)
    static let raised = Color(PixelColor.raisedPanel)
    static let cream = Color(PixelColor.cream)
    static let muted = Color(PixelColor.muted)
    static let gold = Color(PixelColor.gold)
    static let coral = Color(PixelColor.coral)
    static let sea = Color(PixelColor.sea)
    static let blue = Color(PixelColor.blue)

    static func status(_ status: AgentStatus) -> Color {
        switch status {
        case .waiting: coral
        case .working: gold
        case .idle: blue
        }
    }
}
