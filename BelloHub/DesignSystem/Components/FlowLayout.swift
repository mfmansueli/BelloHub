//
//  FlowLayout.swift
//  BelloHub
//

import SwiftUI

/// Places its children in rows and wraps to a new row when one does not fit: tag chips. Follows the reading
/// direction, so in Arabic the rows start on the right: SwiftUI mirrors a custom layout's x positions in
/// right-to-left by itself, so the layout places from the leading edge only. (It used to mirror them as well, which
/// put Arabic chips back on the left; `ListRowContentTests` caught it, ROW-1.)
struct FlowLayout: Layout {
    var spacing: CGFloat = Spacing.sm
    var lineSpacing: CGFloat = Spacing.sm
    /// Centers each row, for a short sentence with a link at the end that may wrap.
    var isCentered = false
    /// Measures a child longer than the row with the row's full width, so its label wraps onto more lines instead of
    /// running past the edge of its card (a long form title on the client's hero did, 2026-12). Off only where a child
    /// must keep its natural single-line width.
    var wrapsLongChildren = true

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(width: proposal.width ?? .infinity, subviews: subviews)
        // An infinite proposal (a list measuring a row's natural size) is answered with the width the rows need: a
        // layout must never report a non-finite size ("Invalid frame dimension").
        let natural = rows.map(\.width).max() ?? 0
        let width = proposal.width.map { $0.isFinite ? $0 : natural } ?? natural
        let height = rows.reduce(0) { $0 + $1.height } + lineSpacing * CGFloat(max(rows.count - 1, 0))
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var rowTop = bounds.minY
        for row in arrange(width: bounds.width, subviews: subviews) {
            let slack = isCentered ? max(bounds.width - row.width, 0) / 2 : 0
            var cursor = bounds.minX + slack
            for item in row.items {
                subviews[item.index].place(at: CGPoint(x: cursor, y: rowTop), proposal: item.proposal)
                cursor += item.size.width + spacing
            }
            rowTop += row.height + lineSpacing
        }
    }

    // MARK: - Rows

    private struct Item {
        let index: Int
        let size: CGSize
        let proposal: ProposedViewSize
    }

    private struct Row {
        var items: [Item] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func arrange(width: CGFloat, subviews: Subviews) -> [Row] {
        var rows: [Row] = []
        var current = Row()
        for (index, subview) in subviews.enumerated() {
            // A child that fits on one line is placed with no proposal, so it keeps its natural size: placing it with
            // its own measured width made "12 hr" wrap onto two lines in a chip (the localization screenshots found it,
            // S11), because text laid out in exactly its measured width can round past it.
            let natural = subview.sizeThatFits(.unspecified)
            // A probe narrower than a touch target is not a row: wrapping a chip into it drew "+ New option" as a tall,
            // narrow capsule with no words (IMG_7885), so such a probe gets the children's natural sizes.
            let wraps = wrapsLongChildren && width >= Spacing.touchTarget && natural.width > width
            let proposal = wraps ? ProposedViewSize(width: width, height: nil) : .unspecified
            let size = wraps ? subview.sizeThatFits(proposal) : natural
            let needed = current.items.isEmpty ? size.width : current.width + spacing + size.width
            if needed > width, !current.items.isEmpty {
                rows.append(current)
                current = Row()
            }
            current.width = current.items.isEmpty ? size.width : current.width + spacing + size.width
            current.height = max(current.height, size.height)
            let placement = wraps ? ProposedViewSize(size) : .unspecified
            current.items.append(Item(index: index, size: size, proposal: placement))
        }
        if !current.items.isEmpty { rows.append(current) }
        return rows
    }
}
