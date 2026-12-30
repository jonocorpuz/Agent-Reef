import CoreGraphics
import Foundation

/// Where a creature is, in scene pixels.
nonisolated struct Swimmer {
    var position: CGPoint
    /// 1 when swimming right, -1 when swimming left.
    var direction: CGFloat = 1
    var showsLabel = true
}

/// Moves the creatures. It remembers where each one is, so that a creature glides
/// to its new depth when its agent's status changes.
final class SwimSimulation {
    private(set) var swimmers: [String: Swimmer] = [:]

    private static let catchUpSpeed: CGFloat = 15
    private static let sinkRate: CGFloat = 0.8
    private static let followRate: CGFloat = 1.6

    /// Advances by `elapsed` seconds. Pass nil to place everyone at rest, without any motion.
    func advance(by elapsed: Double?, agents: [Agent], layout: SceneLayout) {
        removeMissing(agents)
        for (status, group) in Dictionary(grouping: agents, by: \.status) {
            let habitat = Habitat(status: status)
            let group = group.sorted { $0.id < $1.id }
            let grid = PatrolGrid(count: group.count, area: habitat.area(in: layout))
            for (agent, cell) in zip(group, grid.cells) {
                var swimmer = swimmers[agent.id]
                    ?? Swimmer(position: CGPoint(x: cell.startX, y: cell.y))
                swimmer.showsLabel = grid.hasRoomForLabels
                move(&swimmer, in: cell, speed: habitat.speed, elapsed: elapsed)
                swimmers[agent.id] = swimmer
                moveSchool(agent.runningSubagents, behind: swimmer, elapsed: elapsed)
            }
        }
    }

    /// The agent or subagent whose creature is closest to a point, if one is near enough.
    func swimmer(near point: CGPoint, within radius: CGFloat = 15) -> String? {
        func distance(_ swimmer: Swimmer) -> CGFloat {
            hypot(swimmer.position.x - point.x, swimmer.position.y - point.y)
        }
        let nearest = swimmers.min { distance($0.value) < distance($1.value) }
        return nearest.flatMap { distance($0.value) < radius ? $0.key : nil }
    }

    private func removeMissing(_ agents: [Agent]) {
        let present = Set(agents.flatMap { agent in [agent.id] + agent.runningSubagents.map(\.id) })
        swimmers = swimmers.filter { present.contains($0.key) }
    }

    // MARK: Agents

    private func move(_ swimmer: inout Swimmer, in cell: PatrolGrid.Cell, speed: CGFloat, elapsed: Double?) {
        guard let elapsed else {
            swimmer.position = CGPoint(x: cell.startX, y: cell.y)
            return
        }
        patrol(&swimmer, in: cell, speed: speed, elapsed: elapsed)
        swimmer.position.y += (cell.y - swimmer.position.y) * min(1, elapsed * Self.sinkRate)
    }

    private func patrol(_ swimmer: inout Swimmer, in cell: PatrolGrid.Cell, speed: CGFloat, elapsed: Double) {
        let x = swimmer.position.x
        if x < cell.left {
            // Outside its cell after a status change: swim over instead of jumping.
            swimmer.direction = 1
            swimmer.position.x = min(cell.left, x + Self.catchUpSpeed * elapsed)
        } else if x > cell.right {
            swimmer.direction = -1
            swimmer.position.x = max(cell.right, x - Self.catchUpSpeed * elapsed)
        } else {
            let next = x + swimmer.direction * speed * elapsed
            swimmer.position.x = next.clamped(to: cell.left...cell.right)
            if next >= cell.right { swimmer.direction = -1 }
            if next <= cell.left { swimmer.direction = 1 }
        }
    }

    // MARK: Subagents

    /// Subagents trail behind their parent in a loose school, catching up gently when it turns.
    private func moveSchool(_ subagents: [Subagent], behind parent: Swimmer, elapsed: Double?) {
        let pull = elapsed.map { min(1, $0 * Self.followRate) } ?? 1
        for (index, subagent) in subagents.enumerated() {
            let place = Self.placeInSchool(index, behind: parent)
            var minnow = swimmers[subagent.id] ?? Swimmer(position: parent.position)
            minnow.position.x += (place.x - minnow.position.x) * pull
            minnow.position.y += (place.y - minnow.position.y) * pull
            minnow.direction = parent.direction
            swimmers[subagent.id] = minnow
        }
    }

    /// Rows of three, with the middle one slightly ahead.
    private static func placeInSchool(_ index: Int, behind parent: Swimmer) -> CGPoint {
        let column = CGFloat(index / 3), row = CGFloat(index % 3) - 1
        let distance = 15.5 + column * 9.5 + abs(row) * 2.5
        return CGPoint(
            x: parent.position.x - parent.direction * distance,
            y: parent.position.y + row * 6.5)
    }
}

/// Which water a creature lives in, decided by what its agent is doing.
nonisolated private struct Habitat {
    /// Share of the window height, from the top.
    let depth: ClosedRange<Double>
    /// Scene pixels per second.
    let speed: CGFloat

    init(status: AgentStatus) {
        switch status {
        case .waiting: (depth, speed) = (0.37...0.46, 0)
        case .working: (depth, speed) = (0.46...0.67, 8.5)
        case .idle: (depth, speed) = (0.67...0.89, 1.75)
        }
    }

    func area(in layout: SceneLayout) -> CGRect {
        let left: CGFloat = 28   // clear of the cliff
        let right = max(left + 20, CGFloat(layout.openWidth) - 12)
        let height = CGFloat(layout.height)
        return CGRect(
            x: left, y: height * depth.lowerBound,
            width: right - left, height: height * (depth.upperBound - depth.lowerBound))
    }
}
