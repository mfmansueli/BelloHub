//
//  HeroPalette.swift
//  BelloHub
//

import SwiftUI

/// The hero surface is dark in both appearances, so its colors do not switch. Since the 2026-10-10 "graphite and
/// orange" palette it is a neutral graphite with an orange glow in one corner and a faint warm glow in the other. Text
/// on it is measured at the lightest point of the glow, not the average (CLAUDE.md section 5).
///
/// `glowRose` and `glowSage` keep their names from the earlier palette (the tests and `GlowBackdrop` refer to them);
/// they are now the orange glow and the faint warm one.
enum HeroPalette {
    static let gradientStart = Color(hex: 0x262626)
    static let gradientEnd = Color(hex: 0x141414)
    static let glowRose = Color(hex: 0xFF5A1F)
    static let glowSage = Color(hex: 0xFFB48A)
    /// Peak opacity of each glow, which sets the worst-case background for text.
    static let glowRoseOpacity = 0.34
    static let glowSageOpacity = 0.10
    /// Peak opacity of the "mist", a second orange cloud that wanders over an animated hero (`HeroSurface`). Where it
    /// overlaps the orange glow the two add up to `worstGlowOpacity`, which the contrast tests measure.
    static let mistOpacity = 0.16
    /// The strongest orange anywhere on an animated hero: the glow and the mist at their peaks, on top of each other.
    static var worstGlowOpacity: Double { 1 - (1 - glowRoseOpacity) * (1 - mistOpacity) }
    /// Primary text on the hero.
    static let ink = Color(hex: 0xFFFFFF)
    /// Secondary text on the hero. A solid color, so no `.opacity` is ever applied to text.
    static let ink2 = Color(hex: 0xD6D6D3)
    /// An allergy or a sensitivity on the raised block of the hero: its words and its mark.
    static let alert = Color(hex: 0xFFD9D2)
    /// The clients' color (D158) on the hero, which is dark in both appearances: "Last time" and its bar.
    static let clients = Color(hex: 0xD2BBFF)
    /// The one filled button on the hero (Home's Open) and its label.
    static let action = Color(hex: 0xF4F4F3)
    static let onAction = Color(hex: 0x141414)
    /// Quiet chips and secondary buttons on the hero (a lighter graphite).
    static let raised = Color(hex: 0x3A3A3A)
    /// The edge of a chip or a row on the hero: 3:1 over the surface and the glow at its peak (`HeroContrastTests`).
    static let raisedEdge = Color(hex: 0xA6A6A3)
    /// The faint track of a count ring on the hero (`CountRing`). Decorative: the filled arc and the number carry it.
    static let ringTrack = Color(hex: 0x3A3A3A)
    /// The filled arc of a count ring, from its start to its end: a lighter orange than the glow, so the arc keeps 3:1
    /// over the glow and the mist at their peaks (the logo orange there is 2.5:1; `HeroContrastTests`).
    static let ringStart = Color(hex: 0xFF8A5C)
    static let ringEnd = Color(hex: 0xFFB48A)
}
