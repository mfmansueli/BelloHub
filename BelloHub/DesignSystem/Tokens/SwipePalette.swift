//
//  SwipePalette.swift
//  BelloHub
//

import SwiftUI

/// The fills of list swipe actions (a swipe action's `Button` with `.tint(…)`). The system draws a swipe action's title
/// and icon in white on its tint in both appearances, so each fill is one deep tone that keeps white at 4.5:1 in light
/// and dark (7:1 with Increase Contrast). The text tokens they replace failed that: the light brand orange left white
/// at 3.9:1, and in dark mode the text tokens turn light (white on dark-mode sage was 1.6:1). Measured in
/// `SwipePaletteContrastTests`. Destructive actions take `destructive` explicitly: the tab view's selection tint
/// (`MainView`) reaches every list, and a delete swipe with no tint of its own was drawn in it, white on near-white in
/// dark mode (owner, 2026-11-28).
enum SwipePalette {
    /// What the system draws on the fills: their contrast is measured against it.
    static let label = Color.white

    /// The main job of the row (Book on a client row): the deep brand orange.
    static let primary = Color(light: 0xBF3E0A, dark: 0xBF3E0A, lightIncreased: 0x8A2C06, darkIncreased: 0x8A2C06)
    /// A positive or turning-on job (Message, Switch on, choose services): deep sage.
    static let positive = Color(light: 0x1D6638, dark: 0x1D6638, lightIncreased: 0x154D2A, darkIncreased: 0x154D2A)
    /// A third job with no tone of its own (Call): slate.
    static let calm = Color(light: 0x434A5E, dark: 0x434A5E, lightIncreased: 0x2E3446, darkIncreased: 0x2E3446)
    /// Delete and Remove (`role: .destructive`): a deep system-like red.
    static let destructive = Color(light: 0xB42318, dark: 0xB42318, lightIncreased: 0x8F1A12, darkIncreased: 0x8F1A12)
    /// A quiet job that hides or edits (Archive, Answers): graphite.
    static let neutral = Color(light: 0x5E5E5B, dark: 0x5E5E5B, lightIncreased: 0x3D3D3A, darkIncreased: 0x3D3D3A)
}
