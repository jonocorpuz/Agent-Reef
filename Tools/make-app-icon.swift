// Draws the Claude Reef app icon: a fish under a foamy wave at dusk.
//
// Run from the root of the repository:
//
//     xcrun swift Tools/make-app-icon.swift
//
// It rewrites every picture in the app's AppIcon.appiconset, and its Contents.json.
// To write somewhere else, pass a folder as the first argument.
//
// The icon is written below as text, one letter per pixel. There are three drawings, each with
// less detail than the one before, because a big drawing scaled down to 16 pixels turns to mush.

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

// MARK: - Colors

/// What each letter in the drawings stands for. They match the mood of the app's own scene.
/// Letters missing from here, such as ".", are see-through.
let palette: [Character: UInt32] = [
    // Sky, from the top down to the horizon.
    "1": 0x6F5C80, "2": 0xA06F80, "3": 0xD08F78, "4": 0xEDB67E, "5": 0xF7D79B,
    "o": 0xFFE9A3,  // sun

    // Sea, from the wave down to the deep.
    "f": 0xF7F6E4,  // foam
    "c": 0x9CCBBE,  // shallows under the foam
    "A": 0x5FA39F, "B": 0x43808A, "C": 0x2F6676, "D": 0x1F4A5C, "E": 0x16384A,

    // Fish.
    "k": 0x141C22,  // outline
    "a": 0xF08A4B,  // body
    "s": 0xC25F35,  // shade
    "l": 0xFFC27A,  // highlight
    "w": 0xFFFFFF,
]

// MARK: - Drawings

/// One picture in text form, and where its top left corner goes on the icon's body.
struct Sprite {
    let x: Int
    let y: Int
    let art: String
}

/// A complete icon: sprites stacked from back to front on a rounded square body.
///
/// macOS expects a body about 824 wide on a canvas of 1024, and puts icons of any other shape on a
/// gray tile. 26 of 32 and 14 of 16 are the closest that still scale by whole numbers.
struct Drawing {
    /// Width of the whole square canvas, in drawn pixels. The part around the body stays empty.
    let canvas: Int
    /// Width of the rounded square, in drawn pixels.
    let body: Int
    let sprites: [Sprite]
}

/// 64 pixels and up.
let detailed = Drawing(canvas: 32, body: 26, sprites: [
    Sprite(x: 0, y: 0, art: """
        11111111111111111111111111
        11111111111111111111111111
        22222222222222222222222222
        3333333333333oooo333333333
        333333333333oooooo33333333
        444fff44444oooooooo4444444
        4fffffff444oooooooo44fff44
        fffcccffff5oooooooofffffff
        fccAAAccfffffffffffffcccff
        cAAAAAAAccfffffffffccAAAcc
        AAAAAAAAAAcccccccccAAAAAAA
        BBBBBBBBBBBBBBBBBBBBBBBBBB
        BBBBBBBBBBBBBBBBBBBBBBBBBB
        BBBBBBBBBBBBBBBBBBBBBBBBBB
        BBBBBBBBBBBBBBBBBBBBBBBBBB
        CCCCCCCCCCCCCCCCCCCCCCCCCC
        CCCCCCCCCCCCCCCCCCCCCCCCCC
        CCCCCCCCCCCCCCCCCCCCCCCCCC
        CCCCCCCCCCCCCCCCCCCCCCCCCC
        DDDDDDDDDDDDDDDDDDDDDDDDDD
        DDDDDDDDDDDDDDDDDDDDDDDDDD
        DDDDDDDDDDDDDDDDDDDDDDDDDD
        DDDDDDDDDDDDDDDDDDDDDDDDDD
        EEEEEEEEEEEEEEEEEEEEEEEEEE
        EEEEEEEEEEEEEEEEEEEEEEEEEE
        EEEEEEEEEEEEEEEEEEEEEEEEEE
        """),
    Sprite(x: 2, y: 11, art: """
        .........kkkkk........
        .......kksaaaakk......
        kkk...kklllllllkkk....
        klakk.klllllllaaaakk..
        klaaakkllaaaaaaaaaakk.
        .kaaaakaaaaaaaawwwaak.
        .kaaaaaaasaaaaawkkaaak
        .kaaaaaaassaaaawkkaaak
        .ksaaakaasssaaawwwaaak
        ksaaakkaaaaaaaaaaaaakk
        ksskk.kssaaaaaaaaakk..
        kkk...kkssssssssskk...
        ........kkkkkkkkk.....
        """),
])

/// 32 pixels: no sun and no side fin, and fewer bands of color.
let simple = Drawing(canvas: 32, body: 26, sprites: [
    Sprite(x: 0, y: 0, art: """
        11111111111111111111111111
        11111111111111111111111111
        22222222222222222222222222
        22222222222222222222222222
        44444444444444444444444444
        444fff44444444444444444444
        4fffffff4444444444444fff44
        fffBBBffff444444444fffffff
        fBBBBBBBfffffffffffffBBBff
        BBBBBBBBBBfffffffffBBBBBBB
        BBBBBBBBBBBBBBBBBBBBBBBBBB
        BBBBBBBBBBBBBBBBBBBBBBBBBB
        BBBBBBBBBBBBBBBBBBBBBBBBBB
        BBBBBBBBBBBBBBBBBBBBBBBBBB
        BBBBBBBBBBBBBBBBBBBBBBBBBB
        CCCCCCCCCCCCCCCCCCCCCCCCCC
        CCCCCCCCCCCCCCCCCCCCCCCCCC
        CCCCCCCCCCCCCCCCCCCCCCCCCC
        CCCCCCCCCCCCCCCCCCCCCCCCCC
        CCCCCCCCCCCCCCCCCCCCCCCCCC
        DDDDDDDDDDDDDDDDDDDDDDDDDD
        DDDDDDDDDDDDDDDDDDDDDDDDDD
        DDDDDDDDDDDDDDDDDDDDDDDDDD
        DDDDDDDDDDDDDDDDDDDDDDDDDD
        DDDDDDDDDDDDDDDDDDDDDDDDDD
        DDDDDDDDDDDDDDDDDDDDDDDDDD
        """),
    Sprite(x: 2, y: 11, art: """
        .........kkkkk........
        kkk....kkllllkkkk.....
        klakk.klllllllllakk...
        klaaakklllllaaaaaakk..
        .kaaaaklaaaaaawwwaakk.
        .kaaaaaaaaaaaawkkaaak.
        .kaaaaaaaaaaaawkkaaak.
        .kaaaakaaaaaaawwwaakk.
        ksaaakkaaaaaaaaaaakk..
        ksskk.kssssssssskk....
        kkk....kkkkkkkkkk.....
        """),
])

/// 16 pixels: the fish loses its outline, which would leave too little room for the orange.
let tiny = Drawing(canvas: 16, body: 14, sprites: [
    Sprite(x: 0, y: 0, art: """
        11111111111111
        22222222222222
        4fff444444fff4
        fffff4444fffff
        BBBffffffffBBB
        BBBBBBBBBBBBBB
        BBBBBBBBBBBBBB
        BBBBBBBBBBBBBB
        CCCCCCCCCCCCCC
        CCCCCCCCCCCCCC
        CCCCCCCCCCCCCC
        DDDDDDDDDDDDDD
        DDDDDDDDDDDDDD
        DDDDDDDDDDDDDD
        """),
    Sprite(x: 1, y: 6, art: """
        ....llll....
        a..llllaaa..
        aa.laaaawka.
        .aaaaaaakkaa
        aa.aaaaaaaa.
        s..aaaaaaa..
        ....ssss....
        """),
])

// MARK: - Sizes

/// One picture file in the icon set.
struct IconFile {
    /// Size on screen, in points.
    let points: Int
    /// 2 for Retina displays, where a point is two pixels wide.
    let scale: Int

    var pixels: Int { points * scale }
    var name: String { "icon_\(points)x\(points)\(scale == 2 ? "@2x" : "").png" }

    var drawing: Drawing {
        switch pixels {
        case ...16: tiny
        case ...32: simple
        default: detailed
        }
    }
}

let iconFiles = [16, 32, 128, 256, 512].flatMap { points in
    [IconFile(points: points, scale: 1), IconFile(points: points, scale: 2)]
}

// MARK: - Rendering

let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!

func color(_ hex: UInt32, opacity: CGFloat = 1) -> CGColor {
    let channels = [hex >> 16, hex >> 8, hex].map { CGFloat($0 & 0xFF) / 255 }
    return CGColor(colorSpace: colorSpace, components: channels + [opacity])!
}

func render(_ drawing: Drawing, pixels: Int) -> CGImage {
    precondition(pixels % drawing.canvas == 0, "Drawn pixels must scale by a whole number to stay sharp")
    let pixelSize = pixels / drawing.canvas

    let context = CGContext(
        data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0,
        space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    // Core Graphics counts rows from the bottom. Text art counts from the top, so flip it.
    context.translateBy(x: 0, y: CGFloat(pixels))
    context.scaleBy(x: 1, y: -1)

    let margin = (drawing.canvas - drawing.body) / 2 * pixelSize
    let width = drawing.body * pixelSize
    let body = CGRect(x: margin, y: margin, width: width, height: width)
    let outline = roundedSquare(body)

    drawShadow(of: outline, pixels: pixels, in: context)
    context.addPath(outline)
    context.clip()
    for sprite in drawing.sprites {
        draw(sprite, from: body.origin, pixelSize: pixelSize, in: context)
    }
    return context.makeImage()!
}

/// The usual shape of a macOS icon.
func roundedSquare(_ rect: CGRect) -> CGPath {
    let radius = rect.width * 0.225
    return CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil)
}

func drawShadow(of outline: CGPath, pixels: Int, in context: CGContext) {
    let unit = CGFloat(pixels) / 1024
    context.saveGState()
    // Shadows ignore the flip above, so a negative height still means down.
    context.setShadow(
        offset: CGSize(width: 0, height: -10 * unit), blur: 24 * unit, color: color(0x000000, opacity: 0.35))
    context.addPath(outline)
    context.setFillColor(color(0x000000))
    context.fillPath()
    context.restoreGState()
}

func draw(_ sprite: Sprite, from origin: CGPoint, pixelSize: Int, in context: CGContext) {
    for (row, line) in sprite.art.split(separator: "\n").enumerated() {
        for (column, letter) in line.enumerated() {
            guard let hex = palette[letter] else { continue }
            context.setFillColor(color(hex))
            context.fill(CGRect(
                x: Int(origin.x) + (sprite.x + column) * pixelSize,
                y: Int(origin.y) + (sprite.y + row) * pixelSize,
                width: pixelSize, height: pixelSize))
        }
    }
}

// MARK: - Writing the icon set

struct IconError: Error, CustomStringConvertible {
    let description: String
}

func writePNG(_ image: CGImage, to url: URL) throws {
    guard
        let file = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)
    else { throw IconError(description: "Can't create \(url.path)") }
    CGImageDestinationAddImage(file, image, nil)
    guard CGImageDestinationFinalize(file) else { throw IconError(description: "Can't write \(url.path)") }
}

/// The Contents.json file, which tells Xcode what each picture is for.
struct Contents: Encodable {
    struct Entry: Encodable {
        let filename: String
        let idiom = "mac"
        let scale: String
        let size: String
    }

    struct Info: Encodable {
        let author = "xcode"
        let version = 1
    }

    let images: [Entry]
    let info = Info()

    init(_ files: [IconFile]) {
        images = files.map { file in
            Entry(filename: file.name, scale: "\(file.scale)x", size: "\(file.points)x\(file.points)")
        }
    }
}

func writeContents(of files: [IconFile], to url: URL) throws {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    try (encoder.encode(Contents(files)) + Data("\n".utf8)).write(to: url)
}

let folder = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first
    ?? "Dashboard1/Assets.xcassets/AppIcon.appiconset")
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
for file in iconFiles {
    try writePNG(render(file.drawing, pixels: file.pixels), to: folder.appendingPathComponent(file.name))
}
try writeContents(of: iconFiles, to: folder.appendingPathComponent("Contents.json"))
print("Wrote \(iconFiles.count) pictures to \(folder.path)")
