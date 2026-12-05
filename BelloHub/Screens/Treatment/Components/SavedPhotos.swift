//
//  SavedPhotos.swift
//  BelloHub
//

import SwiftUI

/// The visit's before and after on the Saved step (D163, S1), side by side, one over the other at the largest sizes.
struct SavedPhotos: View {
    let before: Data
    let after: Data

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: Spacing.row) { tiles }
            } else {
                HStack(spacing: Spacing.row) { tiles }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("treatmentFlow.saved.photos")
    }

    @ViewBuilder
    private var tiles: some View {
        VisitPhotoTile(kind: .before, data: before)
        VisitPhotoTile(kind: .after, data: after)
    }
}
