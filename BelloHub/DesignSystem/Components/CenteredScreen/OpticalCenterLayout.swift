//
//  OpticalCenterLayout.swift
//  BelloHub
//

import SwiftUI

/// Stacks its subviews from the top (an empty one takes no gap) and puts the last one at the optical center of the
/// height left under them, at least `minHeight` tall. With `centersLast` off it is a plain top-aligned stack. Taller
/// content than `minHeight` just stacks, so the scroll view around it scrolls (the largest text sizes).
struct OpticalCenterLayout: Layout {
    var minHeight: CGFloat = 0
    var spacing: CGFloat
    var centersLast = true
    /// The first subview only measures the height she sees (`CenteredScreen`'s probe): it is the minimum height, takes
    /// no place in the stack and draws nothing.
    var measuresWithFirst = false

    /// The share of the free height that goes above the block. Under one half because the eye puts the middle of a
    /// screen a little higher than its geometric middle; a block at the exact middle looks low.
    static let topShare: CGFloat = 0.4

    /// How far below the stack above it the centered block starts, given the free height around it.
    static func blockOffset(free: CGFloat) -> CGFloat {
        max(0, free) * topShare
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let stack = stacked(subviews)
        let sizes = stack.map { $0.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil)) }
        let shown = sizes.filter { $0.height > 0 }
        let height = shown.reduce(0) { $0 + $1.height } + spacing * CGFloat(max(0, shown.count - 1))
        let width = proposal.width ?? sizes.map(\.width).max() ?? 0
        return CGSize(width: width, height: max(floor(subviews, width: proposal.width), height))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        if measuresWithFirst, let probe = subviews.first {
            probe.place(at: CGPoint(x: bounds.minX, y: bounds.minY), anchor: .topLeading, proposal: .zero)
        }
        let stack = stacked(subviews)
        var top = bounds.minY
        for (index, subview) in stack.enumerated() {
            let size = subview.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            if centersLast && index == stack.count - 1 {
                top += Self.blockOffset(free: bounds.maxY - top - size.height)
            }
            subview.place(
                at: CGPoint(x: bounds.minX, y: top), anchor: .topLeading,
                proposal: ProposedViewSize(width: bounds.width, height: size.height)
            )
            // A view with nothing to show right now (the Calendar's zero-height scroll anchor, a notice that is off)
            // takes no gap, as in a VStack.
            if size.height > 0 { top += size.height + spacing }
        }
    }

    private func stacked(_ subviews: Subviews) -> Subviews.SubSequence {
        measuresWithFirst ? subviews.dropFirst() : subviews[...]
    }

    /// The height the layout fills at least: `minHeight`, or what the probe measures.
    private func floor(_ subviews: Subviews, width: CGFloat?) -> CGFloat {
        guard measuresWithFirst, let probe = subviews.first else { return minHeight }
        return max(minHeight, probe.sizeThatFits(ProposedViewSize(width: width, height: nil)).height)
    }
}
