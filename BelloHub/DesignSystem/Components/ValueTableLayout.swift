//
//  ValueTableLayout.swift
//  BelloHub
//

import SwiftUI

/// One row of a two-column table (the prototype's `.qa.kv`): the label in a column as wide as the table's longest
/// label word needs, the value in the rest, both on one first baseline. Every row of a table takes the same numbers, so
/// all of them stand side by side or all of them stack, and no word is ever split (`ValueTableColumns`).
///
/// Subviews, in order: the label, the value.
struct ValueTableLayout: Layout {
    let columns: ValueTableColumns
    var spacing = Spacing.row
    /// Between the label and the value when the value is under it.
    var lineSpacing = Spacing.xxs

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard subviews.count == 2 else { return .zero }
        let width = proposal.width.flatMap { $0.isFinite ? $0 : nil }
            ?? columns.label + spacing + columns.value
        guard !columns.stacks(in: width, spacing: spacing) else {
            let offered = ProposedViewSize(width: width, height: nil)
            let heights = subviews.map { $0.sizeThatFits(offered).height }
            return CGSize(width: width, height: heights[0] + lineSpacing + heights[1])
        }
        let place = sideBySide(width: width, subviews: subviews)
        return CGSize(width: width, height: place.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        if columns.stacks(in: bounds.width, spacing: spacing) {
            let offered = ProposedViewSize(width: bounds.width, height: nil)
            subviews[0].place(at: bounds.origin, proposal: offered)
            let top = bounds.minY + subviews[0].sizeThatFits(offered).height + lineSpacing
            subviews[1].place(at: CGPoint(x: bounds.minX, y: top), proposal: offered)
            return
        }
        let place = sideBySide(width: bounds.width, subviews: subviews)
        subviews[0].place(
            at: CGPoint(x: bounds.minX, y: bounds.minY + place.labelTop),
            proposal: ProposedViewSize(width: columns.label, height: nil)
        )
        subviews[1].place(
            at: CGPoint(x: bounds.minX + columns.label + spacing, y: bounds.minY + place.valueTop),
            proposal: ProposedViewSize(width: valueWidth(in: bounds.width), height: nil)
        )
    }

    // MARK: - Side by side

    private func valueWidth(in width: CGFloat) -> CGFloat { max(width - columns.label - spacing, 0) }

    private struct Place {
        let labelTop: CGFloat
        let valueTop: CGFloat
        let height: CGFloat
    }

    private func sideBySide(width: CGFloat, subviews: Subviews) -> Place {
        let label = subviews[0].dimensions(in: ProposedViewSize(width: columns.label, height: nil))
        let value = subviews[1].dimensions(in: ProposedViewSize(width: valueWidth(in: width), height: nil))
        let baseline = max(label[.firstTextBaseline], value[.firstTextBaseline])
        let labelTop = baseline - label[.firstTextBaseline]
        let valueTop = baseline - value[.firstTextBaseline]
        return Place(
            labelTop: labelTop, valueTop: valueTop, height: max(labelTop + label.height, valueTop + value.height)
        )
    }
}
