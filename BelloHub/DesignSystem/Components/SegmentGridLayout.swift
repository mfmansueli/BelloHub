//
//  SegmentGridLayout.swift
//  BelloHub
//

import SwiftUI

/// Equal cells in rows: the layout of `SegmentGrid` (SEG-2, D124). Its ideal width is the column count times the
/// widest cell's ideal width (each cell's widest word, `WordFitLayout`) plus the gaps, so inside a `ViewThatFits` the
/// grid shows only while every word fits its cell whole. Every cell of the grid takes the tallest cell's height, so
/// the rows line up. SwiftUI mirrors the x positions in right-to-left by itself (as `FittingGrid`), so the first
/// option sits at the leading edge in Arabic too.
struct SegmentGridLayout: Layout {
    var columns: Int
    var spacing: CGFloat = Spacing.xxs

    /// The columns that lay `count` options out in two rows: 2 x 2 for four, 2 + 1 for three, one above the other for
    /// two. Pure, so the rule is tested without a view.
    static func columnsForTwoRows(count: Int) -> Int {
        max((count + 1) / 2, 1)
    }

    /// The rows `count` options take in `columns` columns.
    static func rows(count: Int, columns: Int) -> Int {
        guard columns > 0 else { return 0 }
        return (count + columns - 1) / columns
    }

    /// Where option `index` sits, counted from the leading edge and the top.
    static func position(of index: Int, columns: Int) -> (row: Int, column: Int) {
        let columns = max(columns, 1)
        return (index / columns, index % columns)
    }

    /// The narrowest width at which every cell of these ideal widths fits its equal share whole. Widths round up: a
    /// cell of 60.2 pt never gets 60.
    static func requiredWidth(cellWidths: [CGFloat], columns: Int, spacing: CGFloat) -> CGFloat {
        guard let widest = cellWidths.max(), columns > 0 else { return 0 }
        return CGFloat(columns) * widest.rounded(.up) + CGFloat(columns - 1) * spacing
    }

    /// Whether cells of these ideal widths fit `width` in `columns` (nil or infinite: unlimited).
    static func fits(cellWidths: [CGFloat], columns: Int, spacing: CGFloat, in width: CGFloat?) -> Bool {
        guard let width, width.isFinite else { return true }
        return requiredWidth(cellWidths: cellWidths, columns: columns, spacing: spacing) <= width
    }

    /// The width of one cell when the grid has `width`.
    static func cellWidth(in width: CGFloat, columns: Int, spacing: CGFloat) -> CGFloat {
        let columns = max(columns, 1)
        return max((width - CGFloat(columns - 1) * spacing) / CGFloat(columns), 0)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard !subviews.isEmpty else { return .zero }
        let width: CGFloat
        if let offered = proposal.width, offered.isFinite {
            width = offered
        } else {
            // The ideal size, which `ViewThatFits` compares with the width it has.
            let ideals = subviews.map { $0.sizeThatFits(.unspecified).width }
            width = Self.requiredWidth(cellWidths: ideals, columns: columns, spacing: spacing)
        }
        let rows = Self.rows(count: subviews.count, columns: columns)
        let height = cellHeight(width: width, subviews: subviews) * CGFloat(rows) + CGFloat(max(rows - 1, 0)) * spacing
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let cell = Self.cellWidth(in: bounds.width, columns: columns, spacing: spacing)
        let height = cellHeight(width: bounds.width, subviews: subviews)
        for index in subviews.indices {
            let spot = Self.position(of: index, columns: columns)
            let origin = CGPoint(
                x: bounds.minX + CGFloat(spot.column) * (cell + spacing),
                y: bounds.minY + CGFloat(spot.row) * (height + spacing)
            )
            subviews[index].place(at: origin, proposal: ProposedViewSize(width: cell, height: height))
        }
    }

    /// The tallest cell at the cell width: every cell takes it.
    private func cellHeight(width: CGFloat, subviews: Subviews) -> CGFloat {
        let cell = Self.cellWidth(in: width, columns: columns, spacing: spacing)
        return subviews.map { $0.sizeThatFits(ProposedViewSize(width: cell, height: nil)).height }.max() ?? 0
    }
}
