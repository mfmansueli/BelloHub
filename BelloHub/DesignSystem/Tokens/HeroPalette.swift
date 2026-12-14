//
//  HeroPalette.swift
//  BelloHub
//

import SwiftUI

/// The hero surface, a dark card in both appearances, in two colorings (D192):
/// - Light, "Anoitecer" (owner, 2026-12-05): the agenda blue `#1F4FA3` to a deep purple `#4A2A8C`, with an orange
///   glow in one corner and a pink one in the other. The graphite was too heavy on the light Home; these are the app's
///   own colors (agenda blue, clients purple, forms pink, brand orange).
/// - Dark: the 2026-10-10 graphite with an orange glow and a faint warm one, unchanged.
///
/// Text on it is measured where the glow and the mist peak over the lighter end of the gradient, not on the average
/// (CLAUDE.md section 5, `HeroContrastTests`). The opacities differ per appearance, so `HeroSurface` asks for them with
/// its color scheme (`opacities(for:)`).
///
/// `glowRose` and `glowSage` keep their names from an earlier palette: they are the top-trailing (orange) glow and the
/// bottom-leading one. Words on a photo do not use this palette (`PhotoOverlayPalette`): they stay on a dark shade.
enum HeroPalette {
    static let gradientStart = Color(light: 0x1F4FA3, dark: 0x262626)
    static let gradientEnd = Color(light: 0x4A2A8C, dark: 0x141414)
    static let glowRose = Color(hex: 0xFF5A1F)
    static let glowSage = Color(light: 0xA1246B, dark: 0xFFB48A)
    /// Primary text on the hero.
    static let ink = Color(hex: 0xFFFFFF)
    /// Secondary text on the hero. A solid color, so no `.opacity` is ever applied to text.
    static let ink2 = Color(light: 0xECEAFB, dark: 0xD6D6D3)
    /// An allergy or a sensitivity on the hero: its words and its mark.
    static let alert = Color(light: 0xFFE3DD, dark: 0xFFD9D2)
    /// A quiet link on the hero ("See what's missing", FD-55): a pale accent, measured on the orange glow at its peak.
    static let accent = Color(light: 0xFFD3BA, dark: 0xFFC2A0)
    /// The clients' color (D158) on the hero: "Last time" and its bar.
    static let clients = Color(light: 0xE4D6FF, dark: 0xD2BBFF)
    /// Quiet chips and secondary buttons on the hero (a deeper blue in light, a lighter graphite in dark).
    static let raised = Color(light: 0x2B4C9B, dark: 0x3A3A3A)
    /// The edge of a chip or a row on the hero: 3:1 over the surface and the glow at its peak (`HeroContrastTests`).
    static let raisedEdge = Color(light: 0xB7B2E8, dark: 0xA6A6A3)

    /// How strong the glows and the mist are at their peak, per appearance.
    struct Opacities: Equatable {
        /// The orange glow from the top trailing corner.
        let glowRose: Double
        /// The glow from the bottom leading corner.
        let glowSage: Double
        /// The "mist", a second orange cloud that wanders over an animated hero (`HeroSurface`).
        let mist: Double

        /// The strongest orange anywhere on an animated hero: the glow and the mist at their peaks, on top of each
        /// other. The contrast tests measure text there.
        var worstGlow: Double { 1 - (1 - glowRose) * (1 - mist) }
    }

    static let lightOpacities = Opacities(glowRose: 0.32, glowSage: 0.36, mist: 0.12)
    static let darkOpacities = Opacities(glowRose: 0.34, glowSage: 0.10, mist: 0.16)

    static func opacities(for scheme: ColorScheme) -> Opacities {
        scheme == .dark ? darkOpacities : lightOpacities
    }
}
