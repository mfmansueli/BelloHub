//
//  WeekBlockGeometry.swift
//  BelloHub
//

import CoreGraphics

/// Where a visit block sits across a week-grid column (F1-02). A column is about 49 pt wide, so two visits at once
/// left 22 pt blocks, under the 24 pt minimum (WCAG 2.5.8) the grid is held to. A block is never narrower than 24 pt:
/// when the overlapping visits do not fit side by side at that width, they fan out over the column, each still 24 pt
/// and each one later in the cluster drawn over the one before (the day view and the week list show every visit in
/// full; this only keeps each block big enough to tap).
enum WeekBlockGeometry {
    /// WCAG 2.5.8's target size; the same as `ReachSize.grid` in the audits.
    static let minimumSide: CGFloat = 24
    /// The space between blocks that share a column.
    static let gap: CGFloat = 2

    struct Placement: Equatable {
        /// From the column's leading edge.
        let leading: CGFloat
        let width: CGFloat
    }

    /// The block of `column` (0-based) of `count` overlapping visits in a column `width` wide.
    static func placement(column: Int, of count: Int, in width: CGFloat) -> Placement {
        let count = max(count, 1)
        let column = min(max(column, 0), count - 1)
        let share = width / CGFloat(count)
        let natural = share - gap
        if natural >= minimumSide || count == 1 {
            return Placement(leading: share * CGFloat(column) + gap / 2, width: max(natural, 0))
        }
        let blockWidth = min(minimumSide, width)
        let step = (width - blockWidth) / CGFloat(count - 1)
        return Placement(leading: step * CGFloat(column), width: blockWidth)
    }

    /// The narrowest block that still says the client's first name; a narrower one (visits sharing a column) says its
    /// first letter, since a name squeezed there broke mid-word ("Juli" over "a"). VoiceOver always reads the whole
    /// visit.
    static let nameWidth: CGFloat = 32

    /// What a block `width` wide shows of `clientName`: the first name, or its first letter.
    static func shortName(_ clientName: String, width: CGFloat) -> String {
        let first = clientName.split(separator: " ").first.map(String.init) ?? clientName
        guard width < nameWidth, let letter = first.first else { return first }
        return String(letter)
    }

    /// A block's height: the visit's length on the scale, never under the minimum side.
    static func height(_ natural: CGFloat) -> CGFloat {
        max(natural, minimumSide)
    }
}
