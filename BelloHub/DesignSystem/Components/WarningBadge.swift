//
//  WarningBadge.swift
//  BelloHub
//

import SwiftUI

/// A small amber disc with an icon on the outer edge of a round picture, at its bottom corner like an iOS badge (her
/// avatar on Home when iCloud is full, HOME-2): the sign that something waits for her, without a banner on the screen.
/// The disc sits outside the circle and touches only its edge (HOME-3): her initials grow with Dynamic Type and fill
/// most of the circle at the large sizes, so a disc over the corner covered a letter (the S at the default size, more
/// at xxxLarge). Ringed in the page color, so it reads on any photo; the icon is `amberText` on `amberBg` (measured
/// by `PaletteContrastTests`). Decorative for VoiceOver: the view that carries it says the same in its accessibility
/// value.
struct WarningBadge: ViewModifier {
    let icon: Icon
    let isShown: Bool
    /// The picture's diameter: where its edge is.
    let diameter: CGFloat
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// The page-colored ring around the disc: the only part allowed over the picture.
    nonisolated static let ring: CGFloat = 2
    /// The disc grows with the text up to here and then stops: the avatar it sits on never grows (it gets smaller at
    /// the accessibility sizes), and at AX3 the icon's own curve would make the disc wider than the avatar.
    nonisolated static let largestSize = DynamicTypeSize.xxxLarge

    func body(content: Content) -> some View {
        let side = Self.side(for: dynamicTypeSize)
        let shift = Self.shift(diameter: diameter, badge: side)
        content.overlay(alignment: .bottomTrailing) {
            if isShown {
                Image(icon: icon)
                    .iconFont(11, weight: .bold)
                    .dynamicTypeSize(...Self.largestSize)
                    .foregroundStyle(Palette.amberText)
                    .frame(width: side, height: side)
                    .background(Palette.amberBg, in: Circle())
                    .overlay { Circle().strokeBorder(Palette.bg, lineWidth: Self.ring) }
                    // Negative padding, not an offset, so right-to-left mirrors it to the bottom left. Alignment
                    // guides on the disc were tried first (HOME-2) and the overlay ignored them: the disc stayed
                    // inside the corner, over the initials.
                    .padding(.bottom, -shift)
                    .padding(.trailing, -shift)
                    .accessibilityHidden(true)
            }
        }
    }

    /// The disc's side at a text size: 22 pt at the default size, growing like an icon up to `largestSize`.
    nonisolated static func side(for dynamicTypeSize: DynamicTypeSize) -> CGFloat {
        IconMetrics.scaled(22, for: min(dynamicTypeSize, largestSize))
    }

    /// How far the disc moves out of the picture's bottom-trailing corner, on each axis, so its center sits on the
    /// picture's diagonal at the distance where only its ring overlaps the circle's edge.
    nonisolated static func shift(diameter: CGFloat, badge: CGFloat) -> CGFloat {
        let radius = diameter / 2
        let centerDistance = radius + badge / 2 - ring
        let center = radius + centerDistance / 2.squareRoot()
        return center - (diameter - badge / 2)
    }
}

extension View {
    /// Puts a `WarningBadge` with `icon` on the outer edge of a round picture `diameter` points wide while `isShown`.
    func warningBadge(_ icon: Icon, isShown: Bool, diameter: CGFloat) -> some View {
        modifier(WarningBadge(icon: icon, isShown: isShown, diameter: diameter))
    }
}

#Preview {
    HStack(spacing: Spacing.xl) {
        Avatar(name: "Sara Lima", id: "preview", size: 48).warningBadge(.cloud, isShown: true, diameter: 48)
        Avatar(name: "Sara Lima", id: "preview", size: 44).warningBadge(.cloud, isShown: true, diameter: 44)
            .dynamicTypeSize(.accessibility3)
    }
    .padding()
    .background(Palette.bg)
}
