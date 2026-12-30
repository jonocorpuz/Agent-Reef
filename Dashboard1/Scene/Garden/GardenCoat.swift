import Foundation

/// The colors of one plant, coral or rock, used as the legend for its pixel art.
///
/// l light, b body, s shade, d deep shade, m moss, n moss in shade
nonisolated struct GardenCoat: Sendable {
    let legend: [Character: PixelColor]

    /// The color of deep water, which everything fades toward with distance.
    private static let deepWater = PixelColor(0x1D4252)
    private static let distantFade = 0.62

    init(light: UInt32, body: UInt32, shade: UInt32, deep: UInt32) {
        legend = [
            "l": PixelColor(light), "b": PixelColor(body), "s": PixelColor(shade), "d": PixelColor(deep),
            "m": PixelColor(0x7F9A58), "n": PixelColor(0x53744C),
        ]
    }

    private init(legend: [Character: PixelColor]) { self.legend = legend }

    /// The same coat as seen through a stretch of water, darker and bluer.
    var distant: GardenCoat {
        GardenCoat(legend: legend.mapValues { $0.mixed(with: Self.deepWater, amount: Self.distantFade) })
    }
}
