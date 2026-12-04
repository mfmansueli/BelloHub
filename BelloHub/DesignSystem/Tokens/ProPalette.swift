//
//  ProPalette.swift
//  BelloHub
//

import SwiftUI

/// The colors of the Pro effects (D178, canvas design/prototype/plano-pro-2026-12): the brand aurora behind the icon,
/// its sparkles, the metal of "PRO", the moving border of a chosen plan, the confetti and light rays of the welcome,
/// and the dark member card with its holographic sheen. Kept out of `Palette` so the core tokens stay small.
///
/// Words drawn over the aurora are measured where its clouds overlap at their peak (`ProContrastTests`); with
/// Increase Contrast the aurora shows at half strength, like the mist.
enum ProPalette {
    // MARK: Aurora

    static let auroraOrange = Color(light: 0xFFC4A8, dark: 0xFF6B33)
    static let auroraPink = Color(light: 0xFFC9DD, dark: 0xFF4F86)
    static let auroraViolet = Color(light: 0xDCCFFF, dark: 0x7C5CFF)

    /// The aurora's clouds, in `AuroraBackdrop`'s order.
    static let auroraColors = [auroraOrange, auroraPink, auroraViolet]

    /// Each cloud's opacity at its center. Light clouds are pastel, so they can be stronger.
    static func auroraOpacities(isDark: Bool, isIncreasedContrast: Bool) -> [Double] {
        let drawn = isDark ? [0.20, 0.12, 0.15] : [0.50, 0.40, 0.40]
        return drawn.map { $0 * (isIncreasedContrast ? 0.5 : 1) }
    }

    /// The twinkling stars around the icon. Decorative.
    static let sparkle = Color(light: 0xE8743F, dark: 0xFFD7C2)

    /// The colored shadow under the floating icon. Decorative.
    static let iconGlow = Color(hex: 0xE84A10).opacity(0.45)

    // MARK: Metal ("PRO")

    /// The metal's body and the light that moves over it. Both read on the aurora at 4.5:1.
    static let metal = Color(light: 0x8F2E06, dark: 0xFFB48F, lightIncreased: 0x6E2204, darkIncreased: 0xFFCDB4)
    static let metalShine = Color(light: 0x9A3B0B, dark: 0xFFE3D3, lightIncreased: 0x7A2C05, darkIncreased: 0xFFF0E8)

    // MARK: Chosen plan

    /// The colors that turn around a chosen plan's border: each reads 3:1 on the row's surface.
    static let borderColors = [
        Color(light: 0xE84A10, dark: 0xFF8A5C),
        Color(light: 0xC4285E, dark: 0xFF4F86),
        Color(light: 0xB8460F, dark: 0xFFB48F)
    ]
    /// The soft glow around a chosen plan. Decorative.
    static let glow = Color(light: 0xE84A10, dark: 0xFF6B33).opacity(0.28)

    // MARK: Welcome

    /// The confetti that falls behind the welcome's words, one color per area of the app and the brand orange.
    static let confetti = [
        Color(hex: 0xFF8A5C), Color(hex: 0xD2BBFF), Color(hex: 0xFFB0D6), Color(hex: 0xA9C7FF), Color(hex: 0x86D9D6),
        Color(hex: 0xE7C46A)
    ]
    /// The light rays that turn behind the welcome's icon. Decorative.
    static let rays = Color(light: 0xE8743F, dark: 0xFFB48F).opacity(0.14)

    // MARK: Member card

    /// The member card is dark in both appearances, like a real card.
    static let cardStart = Color(hex: 0x2B1A13)
    static let cardEnd = Color(hex: 0x100C0B)
    static let cardEdge = Color(hex: 0x6E3A24)
    static let cardInk = Color(hex: 0xF5F5F4)
    static let cardInk2 = Color(hex: 0xD6D6D3)
    /// "PRO" on the card.
    static let cardAccent = Color(hex: 0xFFB48F)
    /// The plan's pill on the card.
    static let cardPill = Color(hex: 0x3D302B)

    /// The colors of the holographic sheen and its strength where it is brightest.
    static let holoColors = [Color(hex: 0xFFB48F), Color(hex: 0xD2BBFF), Color(hex: 0x86D9D6)]
    static let holoOpacity = 0.22
}
