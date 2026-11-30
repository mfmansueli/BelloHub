//
//  WordFitLayout.swift
//  BelloHub
//

import SwiftUI

/// A label that may wrap between its words, whose ideal width is its longest word rather than its whole line. Inside a
/// `FittingGrid` that is what lets a card with "Manicure e pedicure" or "Tatuagem / Micropigmentação" stay in a
/// half-width column on two lines (the profession grid, D115), while a word that cannot fit a column whole still sends
/// the grid to one column: no word is ever broken in the middle (ROW-1).
///
/// The first child is the visible label; the rest are hidden one-line copies of each word (give them `.hidden()`),
/// measured like `SegmentFitLayout` measures its words.
struct WordFitLayout: Layout {
    /// Places the hidden words under the label instead of over it. A tile on glass (`TileLabel`) needs it: the glass
    /// refracts the texts around it, so a hidden copy over the label's icon or next to a chip above was taken for
    /// drawn words by the snapshot harness, which compares the drawing with and without its texts.
    var placesWordsBelow = false

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let label = subviews.first else { return .zero }
        let width: CGFloat
        if let offered = proposal.width, offered.isFinite {
            width = offered
        } else {
            width = Self.widestWord(subviews.dropFirst().map { $0.sizeThatFits(.unspecified).width })
        }
        let size = label.sizeThatFits(ProposedViewSize(width: width, height: nil))
        return CGSize(width: width, height: size.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let label = subviews.first else { return }
        label.place(at: bounds.origin, proposal: ProposedViewSize(width: bounds.width, height: bounds.height))
        // The measured words are hidden: placed only because every subview must be.
        let origin = placesWordsBelow ? CGPoint(x: bounds.minX, y: bounds.maxY) : bounds.origin
        for word in subviews.dropFirst() {
            word.place(at: origin, proposal: .unspecified)
        }
    }

    /// The width the label needs so no word breaks: its widest word, rounded up (a word of 60.2 pt never gets 60).
    /// Pure, so the rule is tested without a view.
    static func widestWord(_ widths: [CGFloat]) -> CGFloat {
        (widths.max() ?? 0).rounded(.up)
    }

    /// The words of a label, split where a line may break.
    static func words(of text: String) -> [String] {
        text.split(whereSeparator: \.isWhitespace).map(String.init)
    }
}
