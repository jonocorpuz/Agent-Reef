import Foundation

/// The open sea seen at an angle, from the horizon to the near water's edge.
nonisolated struct SeaSurfacePainter: BackdropPainter {
    let layout: SceneLayout

    private let water = ColorRamp([0xB9C3A0, 0x7FAFA3, 0x4F8E90])
    private let ripple = PixelColor(0x2F6B75)
    private let glint = PixelColor(0xC9DEC4)
    private let sunGlitter = PixelColor(0xFBE5B0)
    private let horizonLine = PixelColor(0xE9E3BC)
    private let reflection = PixelColor(0x3C4F58)

    init(layout: SceneLayout) { self.layout = layout }

    func paint(on canvas: inout PixelCanvas) {
        // Painted past the resting waterline, because the waves dip below it.
        for y in layout.horizon..<min(canvas.height, layout.waterline + WaveModel.reach) {
            for x in 0..<canvas.width { canvas[x, y] = color(x, y) }
        }
    }

    private func color(_ x: Int, _ y: Int) -> PixelColor {
        let distance = y - layout.horizon
        if distance == 0 { return horizonLine }
        if isSunGlitter(x, y, distance) { return sunGlitter }

        let closeness = min(1, Double(distance) / Double(max(layout.surfaceDepth, 1)))
        // Ripples stretch as they come closer.
        let length = 2 + Int(closeness * 7)
        if SceneNoise.random((x + y * 3) / length, y &* 7) > 0.93 { return glint }

        var color = water.color(at: closeness, x: x, y: y)
        if SceneNoise.random((x + y * 5) / length, y) > 0.86 { color = color.mixed(with: ripple, amount: 0.35) }
        if isIslandReflection(x, y, distance) { color = color.mixed(with: reflection, amount: 0.6) }
        return color
    }

    private func isSunGlitter(_ x: Int, _ y: Int, _ distance: Int) -> Bool {
        let spread = 3 + Double(distance) * 0.7
        return abs(Double(x - layout.sunX)) < spread && SceneNoise.random(x / 3, y) > 0.5
    }

    private func isIslandReflection(_ x: Int, _ y: Int, _ distance: Int) -> Bool {
        let length = layout.islandRise(atColumn: x) * 0.64
        let isSolid = distance < 3 || (x + y).isMultiple(of: 2)
        return Double(distance) < length && isSolid
    }
}
