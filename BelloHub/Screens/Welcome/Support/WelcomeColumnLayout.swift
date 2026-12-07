//
//  WelcomeColumnLayout.swift
//  BelloHub
//

import SwiftUI

/// The welcome's column: the loop's stage, then the rest (caption, mark, headline), placed by `WelcomeFit`. The stage
/// keeps its proportions, so its natural height follows the column's width.
struct WelcomeColumnLayout: Layout {
    /// The visible height between the status bar and the buttons.
    let room: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? WelcomeLoopGeometry.width
        let rest = restHeight(of: subviews, width: width)
        return CGSize(width: width, height: WelcomeFit.height(natural: natural(width), rest: rest, room: room))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        let rest = restHeight(of: subviews, width: bounds.width)
        let placement = WelcomeFit.placement(natural: natural(bounds.width), rest: rest, room: room)
        subviews[0].place(
            at: CGPoint(x: bounds.minX, y: bounds.minY + WelcomeFit.top), anchor: .topLeading,
            proposal: ProposedViewSize(width: bounds.width, height: placement.stageHeight)
        )
        subviews[1].place(
            at: CGPoint(x: bounds.minX, y: bounds.minY + placement.restY), anchor: .topLeading,
            proposal: ProposedViewSize(width: bounds.width, height: rest)
        )
    }

    /// The stage's height at `width`, at most one design point a point: a larger stage would crowd the text without
    /// showing more.
    private func natural(_ width: CGFloat) -> CGFloat {
        min(width, WelcomeLoopGeometry.width) * WelcomeLoopGeometry.height / WelcomeLoopGeometry.width
    }

    private func restHeight(of subviews: Subviews, width: CGFloat) -> CGFloat {
        guard subviews.count == 2 else { return 0 }
        return subviews[1].sizeThatFits(ProposedViewSize(width: width, height: nil)).height
    }
}
