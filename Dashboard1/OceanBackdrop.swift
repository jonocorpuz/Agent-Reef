import CoreGraphics
import Foundation

/// Paints the still scenery into a tiny image that gets scaled up with hard pixel edges.
nonisolated enum OceanBackdrop {
    /// Where the sky meets the far sea.
    static let horizon = 0.235
    /// Where the view cuts through the water, close up. Between the two you look across the surface.
    static let waterline = 0.32
    /// How far the moving waterline swings either way, in pixels.
    static let waveRoom = 3

    static let nearSurface: UInt32 = 0x4F8E90
    static let shallows: UInt32 = 0x6BA5A0

    /// Width of the rock on the left at a given row.
    static func rockWidth(row: Int, height: Int) -> Double {
        8 + noise(Double(row) / 9, 11) * 9 + Double(row) / Double(height) * 4
    }

    /// The sun and island grow with tall windows.
    static func scale(height: Double) -> Double { max(1, height / 195) }

    private typealias RGB = SIMD3<Double>

    private static func rgb(_ hex: UInt32) -> RGB {
        RGB(Double(hex >> 16 & 0xFF), Double(hex >> 8 & 0xFF), Double(hex & 0xFF))
    }

    private static func random(_ x: Int, _ y: Int) -> Double {
        var n = UInt32(truncatingIfNeeded: x &* 374_761_393 &+ y &* 668_265_263)
        n = (n ^ (n >> 13)) &* 1_274_126_177
        return Double((n ^ (n >> 16)) & 0xFFFF) / 65535
    }

    /// Smoothed random values, for clouds and rock.
    private static func noise(_ x: Double, _ y: Double) -> Double {
        let (x0, y0) = (Int(x.rounded(.down)), Int(y.rounded(.down)))
        let (fx, fy) = (x - Double(x0), y - Double(y0))
        let top = random(x0, y0) * (1 - fx) + random(x0 + 1, y0) * fx
        let bottom = random(x0, y0 + 1) * (1 - fx) + random(x0 + 1, y0 + 1) * fx
        return top * (1 - fy) + bottom * fy
    }

    private static let bayer: [Double] = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]

    /// Steps through `stops` in flat bands, blending the edges with a checker pattern.
    private static func ramp(_ stops: [RGB], _ t: Double, _ x: Int, _ y: Int) -> RGB {
        let bands = 14.0
        let stepped = ((t * bands + bayer[(y % 4) * 4 + x % 4] / 16).rounded(.down) / bands).clamped(0, 0.9999)
        let position = stepped * Double(stops.count - 1)
        let index = Int(position)
        return stops[index] + (stops[index + 1] - stops[index]) * (position - Double(index))
    }

    /// `openWidth` is how much of the width isn't covered by the side panel.
    static func image(width: Int, height: Int, openWidth: Int) -> CGImage? {
        guard width > 0, height > 0 else { return nil }
        let sky = [0x6F5C80, 0xB57A7C, 0xE5A678, 0xF7D79B].map { rgb($0) }
        let sea = [shallows, 0x43808A, 0x2B5C6C, 0x1A3D4D, 0x142E3C].map { rgb($0) }
        let surface = [0xB9C3A0, 0x7FAFA3, nearSurface].map { rgb($0) }
        let line = Int(Double(height) * horizon)
        let cut = Int(Double(height) * waterline) - waveRoom
        let sunX = Int(Double(openWidth) * 0.36), sunY = line - Int(7 * scale(height: Double(height)))
        let scale = scale(height: Double(height))
        let islandX = Int(Double(openWidth) * 0.80)

        var bytes = [UInt8](repeating: 255, count: width * height * 4)
        for y in 0..<height {
            for x in 0..<width {
                var color: RGB
                if y < line {
                    color = ramp(sky, Double(y) / Double(line), x, y)
                    let cloud = noise(Double(x) / 16, Double(y) / 2.6) * 0.7 + noise(Double(x) / 5, Double(y)) * 0.3
                    if cloud > 0.66, y > line / 4 { color += (rgb(0xFFEBC4) - color) * 0.45 }
                    let distance = hypot(Double(x - sunX), Double(y - sunY))
                    if distance < 8.5 * scale { color = rgb(0xFFF1C2) }
                    else if distance < 14 * scale, (x + y) % 2 == 0 { color += (rgb(0xFFF1C2) - color) * 0.4 }
                    // Far hills
                    let hill = 3 + noise(Double(x) / 22, 40) * 9 - Double(x) / 9
                    if Double(line - y) < hill { color = rgb(0x8E7186) }
                    // Island
                    let offset = Double(x - islandX) / (21 * scale)
                    if Double(line - y) < (1 - offset * offset) * 11 * scale + noise(Double(x) / 3, 7) * 2 {
                        color = Double(line - y) > (1 - offset * offset) * 11 * scale - 2 ? rgb(0x6E8F56)
                            : (noise(Double(x) / 3, Double(y) / 1.5) > 0.5 ? rgb(0x6A5560) : rgb(0x54434F))
                    }
                } else if y < cut {
                    // The surface, seen at an angle: ripples get longer and further apart as they come closer
                    let near = Double(y - line) / Double(cut - line)
                    color = ramp(surface, near, x, y)
                    let length = 2 + Int(near * 7)
                    if random((x + y * 5) / length, y) > 0.86 { color += (rgb(0x2F6B75) - color) * 0.35 }
                    if random((x + y * 3) / length, y &* 7) > 0.93 { color = rgb(0xC9DEC4) }
                    let offset = Double(x - islandX) / (21 * scale)
                    if Double(y - line) < (1 - offset * offset) * 7 * scale, (x + y) % 2 == 0 || y - line < 3 {
                        color += (rgb(0x3C4F58) - color) * 0.6
                    }
                    let spread = 3 + Double(y - line) * 0.7
                    if abs(Double(x - sunX)) < spread, random(x / 3, y) > 0.5 { color = rgb(0xFBE5B0) }
                    if y == line { color = rgb(0xE9E3BC) }
                } else {
                    let depth = Double(y - cut) / Double(height - cut)
                    color = ramp(sea, depth, x, y)
                    // Slanted light from the surface
                    let ray = noise(Double(x) / 9 + Double(y) / 26, 3)
                    if ray > 0.68, depth < 0.6 { color += (rgb(0xCDEBDD) - color) * 0.10 * (1 - depth / 0.6) }
                }
                // Cliff on the left, from the seabed to a grassy top just above the horizon
                let rock = rockWidth(row: y, height: height)
                let clifftop = Double(line) - 10 * scale + pow(Double(x) / 9, 2) + noise(Double(x) / 3, 31) * 2
                if Double(x) < rock, Double(y) > clifftop {
                    let grain = noise(Double(x) / 2.5, Double(y) / 2)
                    let isEdge = Double(x) > rock - 1.5
                    if Double(y) < clifftop + 2.5 {
                        color = Double(y) < clifftop + 1 ? rgb(0x8FA862) : rgb(0x5F7F4F)
                    } else if y < cut - 2 {
                        color = isEdge ? rgb(0xC08A72) : (grain > 0.62 ? rgb(0x6B5561) : grain > 0.4 ? rgb(0x4E414F) : rgb(0x3C3441))
                    } else if y < cut + waveRoom * 2 {
                        color = isEdge ? rgb(0x4E6A62) : rgb(0x29333C)   // wet band
                    } else {
                        color = isEdge ? rgb(0x47685F) : (grain > 0.55 ? rgb(0x2A4348) : rgb(0x203439))
                    }
                }
                if y > cut {
                    // Seabed
                    let sand = 9 + noise(Double(x) / 18, 21) * 7
                    let above = sand - Double(height - y)
                    if above > 0 {
                        color = above < 1.5 ? rgb(0xA8946C) : (random(x, y) > 0.86 ? rgb(0x5E5B4C) : rgb(0x7B7058))
                        if above > 5, (x + y) % 2 == 0 { color = rgb(0x64604F) }
                    }
                }
                let i = (y * width + x) * 4
                bytes[i] = UInt8(color.x.clamped(0, 255))
                bytes[i + 1] = UInt8(color.y.clamped(0, 255))
                bytes[i + 2] = UInt8(color.z.clamped(0, 255))
            }
        }
        guard let provider = CGDataProvider(data: Data(bytes) as CFData) else { return nil }
        return CGImage(
            width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: width * 4,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue),
            provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
    }
}

nonisolated extension Double {
    func clamped(_ low: Double, _ high: Double) -> Double { min(max(self, low), high) }
}
