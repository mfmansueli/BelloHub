//
//  NoticeTone.swift
//  BelloHub
//

import SwiftUI

/// The color of a level 1 or level 2 notice (D126, DESIGN.md "Notice levels"): the words stay `ink` / `ink2`, the
/// tone only colors the small mark (and, for `.attention`, a status line's words, measured AA on the screen).
enum NoticeTone: Sendable {
    /// Nothing to do: a quiet fact ("Draft saved at 16:42").
    case neutral
    /// Something new to look at ("2 new · answer and check-in").
    case accent
    /// Something to fix or know now ("Not saved", "iCloud is full").
    case attention
    /// What to change before she goes on, where nothing failed ("Start this range at 10 or less").
    case caution
    /// Good news that needs no action.
    case info

    /// The mark's color; every one is 3:1 or more on the screen and on a card (`PaletteContrastTests`).
    var mark: Color {
        switch self {
        case .neutral: Palette.ink2
        case .accent: Palette.roseText
        case .attention: Palette.coralText
        case .caution: Palette.amberText
        case .info: Palette.sageText
        }
    }

    /// A status line's words: `ink2`, `coralText` when something failed, or `amberText` when something must change.
    var text: Color {
        switch self {
        case .attention: Palette.coralText
        case .caution: Palette.amberText
        case .neutral, .accent, .info: Palette.ink2
        }
    }
}
