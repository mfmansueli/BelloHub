//
//  SavedPairThumbnails.swift
//  BelloHub
//

import SwiftUI

/// The visit's before and after, small, on the Saved step's "Create post" row (the canvas, 44 x 56 pt each).
/// Decorative: the row's words say what it does. Two pictures on their own line under the words, not beside them, so a
/// long title keeps its width in every language (ROW-1).
struct SavedPairThumbnails: View {
    let before: Data
    let after: Data

    var body: some View {
        HStack(spacing: Spacing.xs) {
            thumbnail(before)
            thumbnail(after)
        }
        .accessibilityHidden(true)
    }

    private func thumbnail(_ data: Data) -> some View {
        DataImage(data: data)
            .frame(width: Spacing.touchTarget, height: Spacing.gloveTarget)
            .clipShape(RoundedRectangle(
                cornerRadius: Radius.concentric(outer: Radius.control, inset: Spacing.xs), style: .continuous
            ))
    }
}
