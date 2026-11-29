//
//  OpticalCenterLayout.swift
//  BelloHub
//

import SwiftUI

/// Stacks its subviews from the top and puts the last one at the optical center of the height left under them, at
/// least `minHeight` tall. With `centersLast` off it is a plain top-aligned stack. Taller content than `minHeight`
/// just stacks, so the scroll view around it scrolls (the largest text sizes).
struct OpticalCenterLayout: Layout {
    var minHeight: CGFloat
    var spacing: CGFloat
    var centersLast = true

    /// The share of the free height that goes above the block. Under one half because the eye puts the middle of a
    /// screen a little higher than its geometric middle; a block at the exact middle looks low.
    static let topShare: CGFloat = 0.4

    /// How far below the stack above it the centered block starts, given the free height around it.
    static func blockOffset(free: CGFloat) -> CGFloat {
        max(0, free) * topShare
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = subviews.map { $0.sizeThatFits(ProposedViewSize(width: proposal.width, height: nil)) }
        let stacked = sizes.reduce(0) { $0 + $1.height } + spacing * CGFloat(max(0, sizes.count - 1))
        let width = proposal.width ?? sizes.map(\.width).max() ?? 0
        return CGSize(width: width, height: max(minHeight, stacked))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var top = bounds.minY
        for (index, subview) in subviews.enumerated() {
            let size = subview.sizeThatFits(ProposedViewSize(width: bounds.width, height: nil))
            if centersLast && index == subviews.count - 1 {
                top += Self.blockOffset(free: bounds.maxY - top - size.height)
            }
            subview.place(
                at: CGPoint(x: bounds.minX, y: top), anchor: .topLeading,
                proposal: ProposedViewSize(width: bounds.width, height: size.height)
            )
            top += size.height + spacing
        }
    }
}
