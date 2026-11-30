//
//  WarningBadge.swift
//  BelloHub
//

import SwiftUI

/// A small amber disc with an icon at the top corner of a picture (her avatar on Home when iCloud is full, HOME-2): the
/// sign that something waits for her, without a banner on the screen. The disc is ringed in the page color so it reads
/// on any photo; the icon is `amberText` on `amberBg` (measured by `PaletteContrastTests`). Decorative for VoiceOver:
/// the view that carries it says the same in its accessibility value.
struct WarningBadge: ViewModifier {
    let icon: Icon
    let isShown: Bool

    nonisolated private static let overhang: CGFloat = 6

    func body(content: Content) -> some View {
        content.overlay(alignment: .topTrailing) {
            if isShown {
                Image(icon: icon)
                    .iconFont(11, weight: .bold)
                    .foregroundStyle(Palette.amberText)
                    .iconFrame(22)
                    .background(Palette.amberBg, in: Circle())
                    .overlay { Circle().strokeBorder(Palette.bg, lineWidth: 2) }
                    // A third of the disc past the picture's corner, so it covers less of the initials or the face;
                    // guides, not an offset, so right-to-left mirrors it.
                    .alignmentGuide(.top) { $0[.top] + Self.overhang }
                    .alignmentGuide(.trailing) { $0[.trailing] - Self.overhang }
                    .accessibilityHidden(true)
            }
        }
    }
}

extension View {
    /// Puts a `WarningBadge` with `icon` at the top corner while `isShown`.
    func warningBadge(_ icon: Icon, isShown: Bool) -> some View {
        modifier(WarningBadge(icon: icon, isShown: isShown))
    }
}

#Preview {
    Circle().fill(Palette.surface).frame(width: 48, height: 48)
        .warningBadge(.cloud, isShown: true)
        .padding()
        .background(Palette.bg)
}
