//
//  PhotoTileGrid.swift
//  BelloHub
//

import SwiftUI

/// The grid of photo tiles of the client's photos and the visit's details: as many per row as fit, each wide enough for
/// its kind (`PhotoKindBadge.minimumTileSide`), which grows with the text size, so the word is whole at every size.
struct PhotoTileGrid<Content: View>: View {
    @ViewBuilder let content: Content

    @ScaledMetric(relativeTo: .caption) private var scaledSide = PhotoKindBadge.minimumTileSide

    /// Never wider than the narrowest card (375 pt less the gutters and the card's inset), so a column always fits.
    private static var largestSide: CGFloat { 300 }

    var body: some View {
        let side = min(scaledSide, Self.largestSide)
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: side, maximum: max(side, 160)), spacing: Spacing.sm)],
            alignment: .leading, spacing: Spacing.sm
        ) { content }
    }
}
