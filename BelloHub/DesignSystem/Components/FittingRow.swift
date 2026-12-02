//
//  FittingRow.swift
//  BelloHub
//

import SwiftUI

/// Buttons side by side only while every label fits on one line; otherwise one under the other. Deciding by the
/// labels themselves, not by the text size, is what keeps a word whole: a fixed "stack at accessibility sizes" rule
/// let "New appointment" break as "appointme / nt" on an iPhone 15 Pro at a large (not accessibility) size, and a
/// German or Turkish label can be twice as long at the default size. Follows the reading direction: SwiftUI mirrors
/// a custom layout's x positions in right-to-left by itself, so it places from the leading edge only (ROW-1).
struct FittingRow: Layout {
    var spacing: CGFloat = Spacing.sm
    /// Side by side, the children share the width equally and are offered the row's height (tiles that fill it stay
    /// equal when one label wraps); stacked, each takes the full width. For pairs of full buttons and rows of tiles.
    /// Off: each child keeps its natural width (chips), stacked along the leading edge.
    var fillsWidth = false
    /// Side by side, the room left over goes between the children, so the last one sits at the trailing edge (a line
    /// of text with its action at the end). Unlike a `ViewThatFits` of an HStack and a VStack, the children keep
    /// their identity when the row stacks, so a larger text size grows them in place instead of swapping them for
    /// copies (the Dynamic Type audit read the swap as text that does not scale).
    var spreads = false

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard !subviews.isEmpty else { return .zero }
        let naturals = subviews.map { $0.sizeThatFits(.unspecified) }
        let needed = neededWidth(naturals)
        // An infinite or missing proposal (a list measuring its natural size) is answered with what the row needs: a
        // layout must never report a non-finite size.
        let width = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? needed
        if needed <= width {
            if fillsWidth {
                let cell = cellWidth(in: width, count: subviews.count)
                let height = subviews.map { $0.sizeThatFits(ProposedViewSize(width: cell, height: nil)).height }.max()
                return CGSize(width: width, height: height ?? 0)
            }
            let fills = spreads || subviews.contains { $0[Flexible.self] }
            return CGSize(width: fills ? width : needed, height: naturals.map(\.height).max() ?? 0)
        }
        let shown = subviews.filter { !$0[Separator.self] }
        let stacked = shown.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)) }
        let height = stacked.reduce(0) { $0 + $1.height } + gaps(shown.count)
        return CGSize(width: fillsWidth ? width : min(width, stacked.map(\.width).max() ?? 0), height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }
        let naturals = subviews.map { $0.sizeThatFits(.unspecified) }
        if neededWidth(naturals) <= bounds.width {
            let cell = cellWidth(in: bounds.width, count: subviews.count)
            let spare = bounds.width - neededWidth(naturals)
            let flexible = subviews.filter { $0[Flexible.self] }.count
            let stretch = flexible > 0 ? spare / CGFloat(flexible) : 0
            let extra = spreads && flexible == 0 && subviews.count > 1 ? spare / CGFloat(subviews.count - 1) : 0
            var cursor = bounds.minX
            for (index, subview) in subviews.enumerated() {
                // A natural child is placed with no proposal so it keeps its measured single line: text laid out in
                // exactly its measured width can round past it and wrap (see `FlowLayout`).
                let natural = naturals[index].width + (subview[Flexible.self] ? stretch : 0)
                let proposal = fillsWidth ? ProposedViewSize(width: cell, height: bounds.height)
                    : subview[Flexible.self] ? ProposedViewSize(width: natural, height: nil) : .unspecified
                let width = fillsWidth ? cell : natural
                let height = subview.sizeThatFits(proposal).height
                subview.place(at: CGPoint(x: cursor, y: bounds.minY + (bounds.height - height) / 2),
                              proposal: proposal)
                cursor += width + spacing + extra
            }
            return
        }
        var top = bounds.minY
        for subview in subviews {
            // Stacked, a separator between the children has nothing to separate: it takes no room.
            if subview[Separator.self] {
                subview.place(at: CGPoint(x: bounds.minX, y: top), proposal: .zero)
                continue
            }
            let proposal = ProposedViewSize(width: bounds.width, height: nil)
            let size = subview.sizeThatFits(proposal)
            subview.place(
                at: CGPoint(x: bounds.minX, y: top), proposal: ProposedViewSize(width: size.width, height: nil)
            )
            top += size.height + spacing
        }
    }

    // MARK: - Metrics

    /// The width the children need side by side, each label on one line. Rounded up so a label that measures
    /// 120.3 pt never gets 120.
    private func neededWidth(_ naturals: [CGSize]) -> CGFloat {
        let widths = naturals.map { $0.width.rounded(.up) }
        let content = fillsWidth ? (widths.max() ?? 0) * CGFloat(widths.count) : widths.reduce(0, +)
        return content + gaps(widths.count)
    }

    private func cellWidth(in width: CGFloat, count: Int) -> CGFloat {
        max((width - gaps(count)) / CGFloat(max(count, 1)), 0)
    }

    private func gaps(_ count: Int) -> CGFloat {
        spacing * CGFloat(max(count - 1, 0))
    }
}

extension FittingRow {
    /// Marks a child that only separates its neighbours side by side (a dot between links); stacked it is offered no
    /// room, so it must draw nothing at a zero size (a shape with a maximum frame, not a fixed one).
    struct Separator: LayoutValueKey {
        static let defaultValue = false
    }

    /// Marks the child that takes the room left over side by side (the month between the day and the year).
    struct Flexible: LayoutValueKey {
        static let defaultValue = false
    }
}

extension View {
    /// A child of `FittingRow` that shows only while the children sit side by side.
    func fittingRowSeparator() -> some View {
        layoutValue(key: FittingRow.Separator.self, value: true)
    }

    /// The child of `FittingRow` that stretches over the room left beside its neighbours.
    func fittingRowFlexible() -> some View {
        layoutValue(key: FittingRow.Flexible.self, value: true)
    }
}
