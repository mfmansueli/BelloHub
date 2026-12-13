//
//  LabelValueLayout.swift
//  BelloHub
//

import SwiftUI

/// A label and its value (a setting and its choice, a fact and its answer, a section title and its link) on one line
/// only while each fits on one line beside the other; otherwise the value goes under the label, starting at the
/// same edge (ROW-1, D110). Deciding by the two texts themselves, not by the text size, is what keeps both whole:
/// "Fuso horário do negócio" beside "Horário da Europa Central" wrapped both into two cramped lines at the default
/// size and the card cut the label's second line, and a German or Turkish label can be twice the English one.
/// Follows the reading direction: side by side the value sits at the trailing edge. SwiftUI mirrors a custom
/// layout's x positions in right-to-left by itself, so the layout places in leading-to-trailing terms only.
///
/// The first child is the label, the second the value; any other count is stacked. Each text keeps every line it
/// needs (the row grows, nothing is clipped); give both texts `.multilineTextAlignment(.leading)`, which is right in
/// both arrangements because side by side each is one line, and which a `Button` or `Menu` label would otherwise set
/// to centered (a wrapped title's second line started indented at AX3).
struct LabelValueLayout: Layout {
    var spacing: CGFloat = Spacing.row
    /// Between the label and the value when the value is under it.
    var lineSpacing: CGFloat = Spacing.xxs
    /// A fixed label column for a form row whose value is a field (`LabeledFieldRow`): side by side while the label
    /// fits it on one line, and the field takes the rest. Nil: both keep their natural width.
    var labelColumn: CGFloat?
    /// The value under the label even where both fit: a row that stacks at every accessibility size (D139l) keeps the
    /// same two texts when the text grows. Swapped for a stack of copies, the Dynamic Type audit read them as text that
    /// does not scale (F2-11).
    var alwaysStacks = false

    /// Whether a label and a value of these one-line widths sit side by side in `width` (nil or infinite: unlimited).
    /// Pure, so the rule is tested without a view. Widths round up: a label of 120.3 pt never gets 120.
    static func fitsSideBySide(
        label: CGFloat, value: CGFloat, spacing: CGFloat, width: CGFloat?, labelColumn: CGFloat? = nil
    ) -> Bool {
        if let labelColumn { return label.rounded(.up) <= labelColumn }
        guard let width, width.isFinite else { return true }
        return label.rounded(.up) + spacing + value.rounded(.up) <= width
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard !subviews.isEmpty else { return .zero }
        let naturals = subviews.map { $0.sizeThatFits(.unspecified) }
        let offered = proposal.width.flatMap { $0.isFinite ? $0 : nil }
        if subviews.count == 2, fits(naturals, width: offered) {
            if let labelColumn {
                let width = offered ?? labelColumn + spacing + naturals[1].width
                let value = subviews[1].sizeThatFits(ProposedViewSize(width: valueWidth(in: width), height: nil))
                return CGSize(width: width, height: max(naturals[0].height, value.height))
            }
            let needed = naturals[0].width.rounded(.up) + spacing + naturals[1].width.rounded(.up)
            return CGSize(width: offered ?? needed, height: max(naturals[0].height, naturals[1].height))
        }
        let width = offered ?? (naturals.map(\.width).max() ?? 0)
        let stacked = subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)) }
        let height = stacked.reduce(0) { $0 + $1.height } + lineSpacing * CGFloat(max(subviews.count - 1, 0))
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }
        let naturals = subviews.map { $0.sizeThatFits(.unspecified) }
        if subviews.count == 2, fits(naturals, width: bounds.width) {
            placeSideBySide(in: bounds, naturals: naturals, subviews: subviews)
            return
        }
        // Each child is placed with the width it was measured at, not its own measured width: laid out in exactly
        // the width of its longest line, a text can round past it and wrap or cut its last word (see `FlowLayout`),
        // as Clients' "On your list twice" and its Merge did at AX5 (W8 audit, `LineWithAction`). A text still takes
        // only the width it needs, so the stack starts at the same edge either way.
        let proposal = ProposedViewSize(width: bounds.width, height: nil)
        var top = bounds.minY
        for subview in subviews {
            let size = subview.sizeThatFits(proposal)
            subview.place(at: CGPoint(x: bounds.minX, y: top), proposal: proposal)
            top += size.height + lineSpacing
        }
    }

    // MARK: - Side by side

    private func fits(_ naturals: [CGSize], width: CGFloat?) -> Bool {
        !alwaysStacks && Self.fitsSideBySide(
            label: naturals[0].width, value: naturals[1].width, spacing: spacing, width: width,
            labelColumn: labelColumn
        )
    }

    private func valueWidth(in width: CGFloat) -> CGFloat {
        max(width - (labelColumn ?? 0) - spacing, 0)
    }

    private func placeSideBySide(in bounds: CGRect, naturals: [CGSize], subviews: Subviews) {
        let label = subviews[0]
        let value = subviews[1]
        // A text that fits is placed with no proposal, so it keeps its measured single line: laid out in exactly its
        // measured width it can round past it and wrap (see `FlowLayout`).
        label.place(at: CGPoint(x: bounds.minX, y: bounds.midY - naturals[0].height / 2), proposal: .unspecified)
        if labelColumn != nil {
            let width = valueWidth(in: bounds.width)
            let size = value.sizeThatFits(ProposedViewSize(width: width, height: nil))
            value.place(at: CGPoint(x: bounds.maxX - width, y: bounds.midY - size.height / 2),
                        proposal: ProposedViewSize(width: width, height: nil))
            return
        }
        value.place(at: CGPoint(x: bounds.maxX - naturals[1].width, y: bounds.midY - naturals[1].height / 2),
                    proposal: .unspecified)
    }
}
