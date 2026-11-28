//
//  WelcomeColumnLayout.swift
//  BelloHub
//

import SwiftUI

/// Welcome's column (D114): the sample record, then the lockup, the headline and the rows, filling the screen's
/// height; `WelcomeFit` decides whether the record shows and where each block goes. A layout rather than
/// `ViewThatFits` choosing between a column with the record and one without: the swap rebuilt the headline and the
/// rows whenever the text size changed, so VoiceOver lost its place and the Dynamic Type audit lost every text.
/// Here the rows never change identity; only the decorative record (hidden from VoiceOver) moves out of sight.
struct WelcomeColumnLayout: Layout {
    /// The visible height between the status bar and the buttons.
    let room: CGFloat

    /// A record that steps aside is laid out this far above the column, where no scroll or bounce reaches it.
    private static let outOfSight: CGFloat = 10_000

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let (card, rest) = heights(of: subviews, width: width)
        return CGSize(width: width, height: WelcomeFit.height(card: card, rest: rest, room: room))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        let (card, rest) = heights(of: subviews, width: bounds.width)
        let placement = WelcomeFit.placement(card: card, rest: rest, room: room)
        let cardY = placement.cardY.map { bounds.minY + $0 } ?? bounds.minY - Self.outOfSight
        subviews[0].place(
            at: CGPoint(x: bounds.minX, y: cardY), anchor: .topLeading,
            proposal: ProposedViewSize(width: bounds.width, height: card)
        )
        subviews[1].place(
            at: CGPoint(x: bounds.minX, y: bounds.minY + placement.restY), anchor: .topLeading,
            proposal: ProposedViewSize(width: bounds.width, height: rest)
        )
    }

    /// The natural heights of the record and of the rest at `width`.
    private func heights(of subviews: Subviews, width: CGFloat) -> (card: CGFloat, rest: CGFloat) {
        guard subviews.count == 2 else { return (0, 0) }
        let proposal = ProposedViewSize(width: width, height: nil)
        return (subviews[0].sizeThatFits(proposal).height, subviews[1].sizeThatFits(proposal).height)
    }
}
