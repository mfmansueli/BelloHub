//
//  PhotoTileGrid.swift
//  BelloHub
//

import SwiftUI

/// The grid of photo tiles of the client's photos and the visit's details: as many per row as fit, each wide enough for
/// its kind (`PhotoKindBadge.minimumTileSide`), which grows with the text size, so the word is whole at every size.
struct PhotoTileGrid<Content: View>: View {
    @ViewBuilder let content: Content

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .caption) private var scaledSide = PhotoKindBadge.minimumTileSide

    /// Half the narrowest card (375 pt less the gutters and the card's inset): two columns at every size that is not an
    /// accessibility one.
    private static var halfCard: CGFloat { 146 }
    /// The whole of it, so one column always fits.
    private static var wholeCard: CGFloat { 300 }

    var body: some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let side = min(scaledSide, isLarge ? Self.wholeCard : Self.halfCard)
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: side, maximum: isLarge ? .infinity : 160), spacing: Spacing.sm)],
            alignment: .leading, spacing: Spacing.sm
        ) { content }
    }
}
