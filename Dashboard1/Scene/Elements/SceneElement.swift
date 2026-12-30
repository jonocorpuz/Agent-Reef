import Foundation

/// What a moving part of the scene needs to know to draw itself for one frame.
nonisolated struct SceneMoment {
    /// Seconds on a clock that never resets. Everything that moves is a function of this.
    let time: Double
    /// The water's edge at every column.
    let surface: [Int]
    let sinceImpact: Double
    let swellNumber: Int
}

/// A moving part of the scene. Elements hold no changing state: the same moment always looks the same.
nonisolated protocol SceneElement {
    func draw(on canvas: inout PixelCanvas, at moment: SceneMoment)
}
