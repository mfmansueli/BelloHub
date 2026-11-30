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
    /// Good news that needs no action.
    case info

    /// The mark's color; every one is 3:1 or more on the screen and on a card (`PaletteContrastTests`).
    var mark: Color {
        switch self {
        case .neutral: Palette.ink2
        case .accent: Palette.roseText
        case .attention: Palette.coralText
        case .info: Palette.sageText
        }
    }

    /// A status line's words: `ink2`, or `coralText` when something failed.
    var text: Color {
        self == .attention ? Palette.coralText : Palette.ink2
    }
}
