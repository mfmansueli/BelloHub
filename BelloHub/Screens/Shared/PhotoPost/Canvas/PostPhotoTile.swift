//
//  PostPhotoTile.swift
//  BelloHub
//

import SwiftUI

/// One photo of the post in its place, with its word.
struct PostPhotoTile: View {
    let page: PostPage
    let slot: PostLayout.Slot
    let direction: LayoutDirection

    var body: some View {
        if page.pictures.indices.contains(slot.photo) {
            let picture = page.pictures[slot.photo]
            let drawn = page.placement(slot).drawn
            ZStack(alignment: .topLeading) {
                Image(decorative: picture.image, scale: 1)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: drawn.width, height: drawn.height)
                    .offset(x: drawn.minX - slot.clip.minX, y: drawn.minY - slot.clip.minY)
                    .frame(width: slot.clip.width, height: slot.clip.height, alignment: .topLeading)
                    .clipShape(shape)
                    // An inverted photo of skin is alarming, and it is not what is published.
                    .accessibilityIgnoresInvertColors()
                label(picture.label)
            }
            .offset(x: slot.clip.minX, y: slot.clip.minY)
        }
    }

    private func label(_ text: String) -> some View {
        Text(verbatim: text)
            .textCase(.uppercase)
            .font(PostTypography.text(PostTypography.labelSize, weight: .bold))
            .tracking(tracking)
            .foregroundStyle(PostPalette.labelInk)
            .lineLimit(1)
            .minimumScaleFactor(0.4)
            .padding(.horizontal, PostMetrics.labelPadding.width)
            .padding(.vertical, PostMetrics.labelPadding.height)
            .background(PostPalette.label, in: Capsule())
            .padding(PostMetrics.labelInset)
            .frame(width: slot.clip.width, height: slot.clip.height, alignment: alignment)
            .environment(\.layoutDirection, direction)
    }

    /// Letter spacing breaks joined scripts apart (Arabic, Devanagari).
    private var tracking: CGFloat {
        Typography.lineHeightMultiplier(for: page.locale.language) > 1 ? 0 : PostTypography.labelTracking
    }

    private var alignment: Alignment {
        Alignment(horizontal: slot.labelAtEnd ? .trailing : .leading, vertical: slot.labelAtTop ? .top : .bottom)
    }

    private var shape: UnevenRoundedRectangle {
        let radius = PostMetrics.photoRadius
        let left = slot.rounds == .right ? 0 : radius
        let right = slot.rounds == .left ? 0 : radius
        return UnevenRoundedRectangle(
            topLeadingRadius: left, bottomLeadingRadius: left, bottomTrailingRadius: right, topTrailingRadius: right,
            style: .continuous
        )
    }
}
