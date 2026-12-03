//
//  Avatar.swift
//  BelloHub
//

import SwiftUI

/// A circle with a gradient pair chosen by a stable hash of `id` and the initials in the pair's own color, with a thin
/// light rim at the top and a soft shade at the bottom (D159). Shows `photo` instead when there is one, with neither.
/// Decorative: the row that holds it carries the spoken name, so the avatar is hidden from VoiceOver. Smart Invert
/// leaves it alone: a photo of a face and the gradient both look wrong inverted.
struct Avatar: View {
    let name: String
    let id: String
    var size: CGFloat = 44
    var photo: Image?
    @Environment(\.locale) private var locale

    var body: some View {
        let pair = AvatarPalette.pair(for: id)
        ZStack {
            Circle().fill(
                LinearGradient(colors: [pair.start, pair.end], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .shadow(.inner(color: AvatarPalette.shade, radius: size * 0.13, y: -size * 0.15))
                    .shadow(.inner(color: AvatarPalette.rim, radius: 0.5, y: 1))
            )
            if let photo {
                photo.resizable().scaledToFill()
            } else {
                Text(verbatim: Initials.make(from: name, locale: locale))
                    .font(initialsFont)
                    .foregroundStyle(pair.text)
                    .minimumScaleFactor(0.7)
            }
        }
        .frame(width: size, height: size)
        // Clipped after the frame (owner, 2026-11-28): a photo scaled to fill is larger than the circle, and clipping
        // it before the frame let a tall or wide photo spill past the circle's edge.
        .clipShape(Circle())
        .accessibilityIgnoresInvertColors()
        .accessibilityHidden(true)
    }

    private var initialsFont: Font {
        .custom(FontRegistry.sansFamily, size: size * 0.34, relativeTo: .subheadline).weight(.semibold)
    }
}
