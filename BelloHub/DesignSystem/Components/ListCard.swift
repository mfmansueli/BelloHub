//
//  ListCard.swift
//  BelloHub
//

import SwiftUI

/// A card of rows with dividers that start at the card's inner margin, as the approved drawings have them.
/// Rows are the caller's views; each row should be one combined accessibility element.
struct ListCard<Content: View>: View {
    /// Where the dividers start, measured from the leading edge.
    var dividerInset: CGFloat = Spacing.md
    @ViewBuilder var content: Content
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// At the accessibility sizes a row's picture moves above its words (`ListRowContent`), so the words, and the line
    /// with them, start at the card's margin.
    private var inset: CGFloat {
        dynamicTypeSize.isAccessibilitySize ? min(dividerInset, Spacing.md) : dividerInset
    }

    var body: some View {
        VStack(spacing: 0) {
            Group(subviews: content) { subviews in
                ForEach(Array(subviews.enumerated()), id: \.element.id) { index, subview in
                    if index > 0 {
                        Rectangle().fill(Palette.hairline).frame(height: 1)
                            .padding(.leading, inset)
                            .accessibilityHidden(true)
                    }
                    subview
                }
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
        .belloCard()
    }
}
