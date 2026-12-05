//
//  BeforeAfterLayout.swift
//  BelloHub
//

import SwiftUI

/// Two boxes and the arrow between them: side by side while each box holds its longest word whole, one above the other
/// when not. One layout rather than `ViewThatFits`, so a box she is typing in keeps its focus when it moves.
///
/// Subviews, in order: the first box, the arrow, the second box. The arrow gets a tall space when the boxes stand side
/// by side and a wide one when they are stacked, which is how it knows where to point.
struct BeforeAfterLayout: Layout {
    /// The width a box needs.
    let column: CGFloat
    let arrowSide: CGFloat
    let stacks: Bool

    private static let gap = Spacing.sm

    /// What is left for the two boxes beside the arrow.
    static func isStacked(width: CGFloat, column: CGFloat, arrowSide: CGFloat) -> Bool {
        width < 2 * column + arrowSide + 2 * gap
    }

    private func isStacked(_ width: CGFloat) -> Bool {
        stacks || Self.isStacked(width: width, column: column, arrowSide: arrowSide)
    }

    private func width(for proposal: ProposedViewSize) -> CGFloat {
        guard let offered = proposal.width, offered.isFinite else {
            return stacks ? column : 2 * column + arrowSide + 2 * Self.gap
        }
        return offered
    }

    private func boxWidth(_ width: CGFloat) -> CGFloat {
        max((width - arrowSide - 2 * Self.gap) / 2, 0)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard subviews.count == 3 else { return .zero }
        let width = width(for: proposal)
        let stacked = isStacked(width)
        let box = ProposedViewSize(width: stacked ? width : boxWidth(width), height: nil)
        let first = subviews[0].sizeThatFits(box).height
        let second = subviews[2].sizeThatFits(box).height
        return CGSize(
            width: width, height: stacked ? first + second + arrowSide + 2 * Self.gap : max(first, second)
        )
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 3 else { return }
        if isStacked(bounds.width) {
            let box = ProposedViewSize(width: bounds.width, height: nil)
            let first = subviews[0].sizeThatFits(box).height
            let second = subviews[2].sizeThatFits(box).height
            var top = bounds.minY
            for (subview, height) in zip(subviews, [first, arrowSide, second]) {
                place(subview, at: CGPoint(x: bounds.minX, y: top), size: CGSize(width: bounds.width, height: height))
                top += height + Self.gap
            }
        } else {
            let box = CGSize(width: boxWidth(bounds.width), height: bounds.height)
            let arrow = CGSize(width: arrowSide, height: bounds.height)
            place(subviews[0], at: bounds.origin, size: box)
            place(subviews[1], at: CGPoint(x: bounds.minX + box.width + Self.gap, y: bounds.minY), size: arrow)
            place(subviews[2], at: CGPoint(x: bounds.maxX - box.width, y: bounds.minY), size: box)
        }
    }

    private func place(_ subview: LayoutSubview, at point: CGPoint, size: CGSize) {
        subview.place(at: point, anchor: .topLeading, proposal: ProposedViewSize(size))
    }
}
