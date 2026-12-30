import CoreGraphics

/// Splits a band of water into cells, one per creature, so that none of them overlap.
nonisolated struct PatrolGrid {
    /// The stretch of water one creature swims back and forth in.
    struct Cell {
        let left: CGFloat
        let right: CGFloat
        let y: CGFloat
        /// Where a creature first appears. Spread out so that neighbors don't line up.
        let startX: CGFloat
    }

    let cells: [Cell]
    /// False when the band is too crowded for names to fit.
    let hasRoomForLabels: Bool

    private struct Arrangement {
        let rows: Int
        let columns: Int
        let columnWidth: CGFloat

        init(count: Int, area: CGRect, rowHeight: CGFloat) {
            rows = Int(area.height / rowHeight).clamped(to: 1...max(count, 1))
            columns = (count + rows - 1) / rows
            columnWidth = area.width / CGFloat(max(columns, 1))
        }
    }

    init(count: Int, area: CGRect) {
        let roomy = Arrangement(count: count, area: area, rowHeight: 20)
        let hasRoom = roomy.columns <= 1 || roomy.columnWidth >= 60
        let grid = hasRoom ? roomy : Arrangement(count: count, area: area, rowHeight: 14)

        // Keeps half a label, or half a creature, inside the cell.
        let margin = min(hasRoom && grid.columns > 1 ? 23 : 10, grid.columnWidth / 2)

        hasRoomForLabels = hasRoom
        cells = (0..<count).map { index in
            let column = CGFloat(index / grid.rows), row = CGFloat(index % grid.rows)
            let left = area.minX + grid.columnWidth * column + margin
            let right = max(left, left + grid.columnWidth - 2 * margin)
            let spread = (CGFloat(index) * 0.618 + 0.4).truncatingRemainder(dividingBy: 1)
            return Cell(
                left: left,
                right: right,
                y: area.minY + area.height * (row + 0.5) / CGFloat(grid.rows),
                startX: left + (right - left) * spread)
        }
    }
}
