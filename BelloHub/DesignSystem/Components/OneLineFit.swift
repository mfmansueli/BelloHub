//
//  OneLineFit.swift
//  BelloHub
//

import SwiftUI

/// Keeps a short label on one line whenever the room it is offered holds that line, give or take a point, and lets it
/// wrap only when the room is really narrower (a long label at a large text size). Why: a chip measured at its
/// natural width was then laid out in a frame rounded to the pixel grid a hair narrower than the text, so "12 hr"
/// broke onto two lines and "3 times" sat a fraction of a point short of its text, which the accessibility audit
/// reports as clipped (LS-1). Placing the label with no proposal while it fits leaves the rounding nothing to cut.
struct OneLineFit: Layout {
    /// How far below its one-line width a label may be offered and still keep the line: rounding moves a frame by
    /// less than a pixel, never a whole point.
    static let tolerance: CGFloat = 1

    /// Whether a label whose one line is `ideal` points wide keeps that line in the room `offered` (none: unlimited).
    static func keepsOneLine(ideal: CGFloat, offered: CGFloat?) -> Bool {
        guard let offered, offered.isFinite else { return true }
        return offered >= ideal - tolerance
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let label = subviews.first else { return .zero }
        let ideal = label.sizeThatFits(.unspecified)
        guard Self.keepsOneLine(ideal: ideal.width, offered: proposal.width) else {
            return label.sizeThatFits(proposal)
        }
        // Whole points up, so the frame the parent rounds is never narrower than the line.
        return CGSize(width: ideal.width.rounded(.up), height: ideal.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let label = subviews.first else { return }
        let ideal = label.sizeThatFits(.unspecified)
        if Self.keepsOneLine(ideal: ideal.width, offered: bounds.width) {
            label.place(at: CGPoint(x: bounds.midX, y: bounds.midY), anchor: .center, proposal: .unspecified)
        } else {
            label.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
        }
    }
}
