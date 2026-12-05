//
//  OptionCheckRowLayout.swift
//  BelloHub
//

import SwiftUI

/// How `OptionCheckRow` arranges its tag dot, its words and its check: the check beside the words while their longest
/// word fits whole there, and under them otherwise (beside it, German "Übernehmen" broke at a large text size). One
/// layout and not a `ViewThatFits` of two stacks, so the words stay the same view when the row changes arrangement: the
/// Dynamic Type audit reads text inside a `ViewThatFits` as text that does not scale (pt-BR "Vermelhidão", de "Kalte
/// Kompresse" in the reaction sheet). Follows the reading direction: SwiftUI mirrors a custom layout's x positions in
/// right-to-left by itself, so it places from the leading edge only.
///
/// Children, in order: the dot (only when `hasDot`), the words, the check.
struct OptionCheckRowLayout: Layout {
    /// The width of the longest word of the words, in the chosen (wider) weight.
    let widestWord: CGFloat
    let hasDot: Bool
    /// The check takes its own line under the words when they stack; otherwise it takes no room there.
    let showsCheckUnder: Bool
    var spacing: CGFloat = Spacing.row
    var lineSpacing: CGFloat = Spacing.xs

    /// Whether the longest word fits whole between the dot and the check. Pure, so the rule is tested without a view.
    /// Widths round up: a word of 120.3 pt never gets 120.
    static func fitsBeside(
        dotWidth: CGFloat?, widestWord: CGFloat, checkWidth: CGFloat, spacing: CGFloat, width: CGFloat
    ) -> Bool {
        let dot = dotWidth.map { $0.rounded(.up) + spacing } ?? 0
        return dot + widestWord.rounded(.up) + spacing + checkWidth.rounded(.up) <= width
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let parts = parts(of: subviews) else { return .zero }
        let width = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? naturalWidth(parts)
        let frame = arrange(parts, width: width)
        return CGSize(width: width, height: frame.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let parts = parts(of: subviews) else { return }
        let frame = arrange(parts, width: bounds.width)
        let lineMid = bounds.minY + frame.lineHeight / 2
        if let dot = parts.dot {
            let size = dot.sizeThatFits(.unspecified)
            dot.place(at: CGPoint(x: bounds.minX, y: lineMid - size.height / 2), proposal: .unspecified)
        }
        let wordsProposal = ProposedViewSize(width: frame.wordsWidth, height: nil)
        let wordsHeight = parts.words.sizeThatFits(wordsProposal).height
        parts.words.place(
            at: CGPoint(x: bounds.minX + frame.wordsLeading, y: lineMid - wordsHeight / 2), proposal: wordsProposal
        )
        let check = parts.check.sizeThatFits(.unspecified)
        let checkTop = frame.isBeside || !showsCheckUnder
            ? lineMid - check.height / 2
            : bounds.minY + frame.lineHeight + lineSpacing
        parts.check.place(at: CGPoint(x: bounds.maxX - check.width, y: checkTop), proposal: .unspecified)
    }

    // MARK: - Arrangement

    private struct Parts {
        let dot: LayoutSubview?
        let words: LayoutSubview
        let check: LayoutSubview
    }

    private struct Frame {
        let isBeside: Bool
        let wordsLeading: CGFloat
        let wordsWidth: CGFloat
        let lineHeight: CGFloat
        let height: CGFloat
    }

    private func parts(of subviews: Subviews) -> Parts? {
        let count = hasDot ? 3 : 2
        guard subviews.count == count else { return nil }
        return Parts(
            dot: hasDot ? subviews[0] : nil, words: subviews[count - 2], check: subviews[count - 1]
        )
    }

    private func naturalWidth(_ parts: Parts) -> CGFloat {
        let dot = parts.dot.map { $0.sizeThatFits(.unspecified).width + spacing } ?? 0
        return dot + parts.words.sizeThatFits(.unspecified).width + spacing
            + parts.check.sizeThatFits(.unspecified).width
    }

    private func arrange(_ parts: Parts, width: CGFloat) -> Frame {
        let dot = parts.dot?.sizeThatFits(.unspecified) ?? .zero
        let check = parts.check.sizeThatFits(.unspecified)
        let isBeside = Self.fitsBeside(
            dotWidth: parts.dot == nil ? nil : dot.width, widestWord: widestWord, checkWidth: check.width,
            spacing: spacing, width: width
        )
        let leading = parts.dot == nil ? 0 : dot.width + spacing
        let wordsWidth = max(width - leading - (isBeside ? spacing + check.width : 0), 0)
        let words = parts.words.sizeThatFits(ProposedViewSize(width: wordsWidth, height: nil))
        let line = max(dot.height, words.height, isBeside ? check.height : 0)
        let under = !isBeside && showsCheckUnder ? lineSpacing + check.height : 0
        return Frame(
            isBeside: isBeside, wordsLeading: leading, wordsWidth: wordsWidth, lineHeight: line, height: line + under
        )
    }
}
