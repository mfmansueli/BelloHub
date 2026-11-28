//
//  SegmentFitLayout.swift
//  BelloHub
//

import SwiftUI

/// Holds a system segmented control and one hidden copy of each segment's word (in `Typography.systemSegmentLabel`),
/// and asks for the width at which every word fits its segment whole (SEG-1, D113). Inside a `ViewThatFits` that is
/// what decides between the segments and a menu: the segments show only while each word fits, in any language and on
/// any width; the system control would cut the word instead ("Wochen…", "Seman…"). Measuring the words themselves, as
/// `LabelValueLayout` does, is the point: a fixed "menu at the accessibility sizes" switch let the default size cut
/// German, Turkish, Indonesian, Hindi and Portuguese words.
///
/// The first child is the control, the rest are the measured words (give them `.hidden()`); with a width offered the
/// control takes all of it, as a segmented control does.
struct SegmentFitLayout: Layout {
    /// The room kept on each side of a segment's word. iOS 26 cuts a word once it comes within about 3.7 pt of its
    /// segment's edges, and its own fitted width keeps 9 pt (both measured, `SegmentedChoiceRowTests`). 6 pt keeps
    /// every word clear of the edge and of the chosen segment's glass, Bold Text included, while the four English
    /// sections still fit a 375 pt iPhone ("Documents" needs 356 pt at 9 pt, 332 pt at 6 pt).
    static let wordInset: CGFloat = 6

    /// The narrowest width at which every word of these one-line widths fits its segment whole. The segments share the
    /// width equally, so the widest word decides. Widths round up: a word of 60.2 pt never gets 60.
    static func requiredWidth(wordWidths: [CGFloat]) -> CGFloat {
        guard let widest = wordWidths.max() else { return 0 }
        return CGFloat(wordWidths.count) * (widest.rounded(.up) + 2 * wordInset)
    }

    /// Whether segments with words of these widths fit `width` (nil or infinite: unlimited). Pure, so the rule is
    /// tested without a view.
    static func fits(wordWidths: [CGFloat], in width: CGFloat?) -> Bool {
        guard let width, width.isFinite else { return true }
        return requiredWidth(wordWidths: wordWidths) <= width
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let control = subviews.first else { return .zero }
        guard let width = proposal.width, width.isFinite else {
            // The ideal size, which `ViewThatFits` compares with the width it has: the width the words need.
            let words = subviews.dropFirst().map { $0.sizeThatFits(.unspecified).width }
            return CGSize(
                width: Self.requiredWidth(wordWidths: words), height: control.sizeThatFits(.unspecified).height
            )
        }
        let size = control.sizeThatFits(ProposedViewSize(width: width, height: proposal.height))
        return CGSize(width: width, height: size.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let control = subviews.first else { return }
        control.place(at: bounds.origin, proposal: ProposedViewSize(width: bounds.width, height: bounds.height))
        // The measured words are hidden: placed only because every subview must be.
        for word in subviews.dropFirst() {
            word.place(at: bounds.origin, proposal: .unspecified)
        }
    }
}
