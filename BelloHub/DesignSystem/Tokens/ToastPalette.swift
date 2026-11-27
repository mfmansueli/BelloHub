//
//  ToastPalette.swift
//  BelloHub
//

import SwiftUI

/// The toast's own colors, an area namespace like `HeroPalette` (docs/plans/toasts.md sections 1.2 and 1.14).
///
/// Opaque on purpose, not Liquid Glass: the pill rides over anything (the hero's orange glow, client photos, the
/// camera, the glass navigation bar), and text on glass changes with what is under it. An opaque graphite gives one
/// pair per appearance that `ToastContrastTests` measures, and it looks the same with Reduce Transparency. It stays
/// dark in light mode too, so it reads as "a message from the app", not as one more card.
///
/// The discs are the bright family colors with a graphite glyph: on a dark pill that clears 3:1 against the fill and
/// against the glyph with room to spare in every appearance (an ivory glyph on a mid green did not, in dark).
enum ToastPalette {
    /// The pill. One step above `Palette.surface` in dark, so it separates from the near-black page.
    static let fill = Color(light: 0x1F1F1F, dark: 0x333333)
    /// The message: ivory on graphite in every case.
    static let ink = Color(hex: 0xFAFAF9)
    /// The 1 pt edge, which carries the 3:1 boundary where the fill alone would not (the dark page, the hero).
    static let rim = Color(light: 0x7A7A7A, dark: 0x7A7A7A, lightIncreased: 0x7A7A7A, darkIncreased: 0x9E9E9E)

    /// The button capsule and the spinner. The pill is graphite in every appearance, so they take the dark
    /// appearance's bright orange always: `Palette.action` turns deep burnt orange under light Increase Contrast
    /// (for the ivory page), which on graphite would drop to 2.3:1.
    static let action = Color(hex: 0xFF6B33)
    /// The button label on `action`: graphite, pure black with Increase Contrast.
    static let onAction = Color(light: 0x141414, dark: 0x141414, lightIncreased: 0x000000, darkIncreased: 0x000000)

    // MARK: Discs (the kind's round icon)

    /// `done` and `sent`: the confirmed green.
    static let doneDisc = Color(hex: 0x4CC27A)
    /// `waiting`: amber, saved here and waiting for the network.
    static let waitingDisc = Color(hex: 0xF0B33C)
    /// `problem`: red, never the brand orange.
    static let problemDisc = Color(hex: 0xFF8A7E)
    /// The check, plane, clock and "!" on a disc.
    static let glyph = Color(hex: 0x141414)
}
