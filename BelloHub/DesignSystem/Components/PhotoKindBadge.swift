//
//  PhotoKindBadge.swift
//  BelloHub
//

import SwiftUI

/// What a photo shows ("Before", "After", "Progress") in a small capsule over its corner (D143, the canvas). The label
/// and the scrim are the ones already measured over any photo (`FramingPalette`): white text keeps 4.5:1 on a white
/// photo, the worst point, in both appearances, 7:1 with Increase Contrast (`PhotoKindBadgeTests`). It never cuts or
/// shrinks its word: the tile under it grows with the text size (`minimumTileSide`).
struct PhotoKindBadge: View {
    static let label = FramingPalette.label
    static let scrim = FramingPalette.scrim
    /// The narrowest tile that holds the longest word of the fourteen localizations at the default text size; scale it
    /// with the text size (`.caption`).
    static let minimumTileSide: CGFloat = 104

    let text: Text

    var body: some View {
        text
            .font(Typography.caption)
            .foregroundStyle(Self.label)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, Spacing.sm)
            .padding(.vertical, Spacing.xs)
            .background(Self.scrim, in: Capsule())
            .padding(Spacing.xs)
    }
}

#if DEBUG
#Preview {
    HStack {
        Palette.sunken.frame(width: 160, height: 190).overlay(alignment: .topLeading) {
            PhotoKindBadge(text: Text(verbatim: "Antes"))
        }
        Palette.ink.frame(width: 160, height: 190).overlay(alignment: .topLeading) {
            PhotoKindBadge(text: Text(verbatim: "Depois"))
        }
    }
    .padding()
    .background(Palette.bg)
}
#endif
