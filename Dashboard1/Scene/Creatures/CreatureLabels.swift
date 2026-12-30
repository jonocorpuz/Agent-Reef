import AppKit
import SwiftUI

/// The name tags under the creatures. They are separate layers because small text needs
/// the screen's full sharpness, and Core Animation can move them without redrawing the text.
final class CreatureLabels {
    let layer = CALayer()

    private var tags: [String: NameTag] = [:]

    func update(agents: [Agent], swimmers: [String: Swimmer], selection: String?, time: Double, contentsScale: CGFloat) {
        removeMissing(agents)
        for agent in agents {
            guard let swimmer = swimmers[agent.id] else { continue }
            let tag = tags[agent.id] ?? addTag(for: agent.id)
            let isSelected = agent.id == selection
            tag.isHidden = !(swimmer.showsLabel || isSelected)
            guard !tag.isHidden else { continue }

            let pose = CreaturePose(agent: agent, swimmer: swimmer, time: time)
            tag.show(NameTag.Content(name: agent.name, isSelected: isSelected, contentsScale: contentsScale))
            tag.zPosition = isSelected ? 1 : 0
            tag.position = CGPoint(
                x: CGFloat(pose.centerX) * SceneLayout.pixelSize,
                y: CGFloat(pose.bottom + 2) * SceneLayout.pixelSize)
        }
    }

    private func addTag(for id: String) -> NameTag {
        let tag = NameTag()
        layer.addSublayer(tag)
        tags[id] = tag
        return tag
    }

    private func removeMissing(_ agents: [Agent]) {
        let present = Set(agents.map(\.id))
        for (id, tag) in tags where !present.contains(id) {
            tag.removeFromSuperlayer()
            tags[id] = nil
        }
    }
}

/// One name tag. Its position is the middle of its top edge.
private final class NameTag: CALayer {
    struct Content: Equatable {
        var name: String
        var isSelected: Bool
        var contentsScale: CGFloat
    }

    private static let font = NSFont.monospacedSystemFont(ofSize: 11, weight: .semibold)
    private static let longestName = 24
    private static let padding = CGSize(width: 6, height: 1)

    private var content: Content?
    private let textLayer = CATextLayer()

    override init() {
        super.init()
        anchorPoint = CGPoint(x: 0.5, y: 0)
        addSublayer(textLayer)
    }

    override init(layer: Any) { super.init(layer: layer) }

    @available(*, unavailable) required init?(coder: NSCoder) { fatalError("Not used from a storyboard") }

    /// Lays the text out again only when something about it changed.
    func show(_ newContent: Content) {
        guard newContent != content else { return }
        content = newContent

        let name = newContent.name.count > Self.longestName
            ? newContent.name.prefix(Self.longestName - 1) + "…"
            : newContent.name[...]
        let text = NSAttributedString(string: String(name), attributes: [
            .font: Self.font,
            .foregroundColor: NSColor(newContent.isSelected ? Palette.ink : Palette.cream),
        ])
        let size = text.size()
        let textSize = CGSize(width: size.width.rounded(.up), height: size.height.rounded(.up))

        textLayer.string = text
        textLayer.contentsScale = newContent.contentsScale
        textLayer.frame = CGRect(origin: CGPoint(x: Self.padding.width, y: Self.padding.height), size: textSize)
        bounds.size = CGSize(
            width: textSize.width + Self.padding.width * 2,
            height: textSize.height + Self.padding.height * 2)
        backgroundColor = NSColor(newContent.isSelected ? Palette.cream : Palette.ink.opacity(0.72)).cgColor
    }
}
