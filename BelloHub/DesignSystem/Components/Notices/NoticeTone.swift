//
//  NoticeTone.swift
//  BelloHub
//

import SwiftUI

/// The color of a level 1 or level 2 notice (D126, DESIGN.md "Notice levels"): the words stay `ink` / `ink2`, the tone
/// only colors the small mark (and, for `.warning`, `.attention` and `.info`, a status line's words, measured AA on
/// the screen).
enum NoticeTone: Sendable {
    /// Nothing to do: a quiet fact ("Draft saved at 16:42").
    case neutral
    /// Something new to look at ("2 new · answer and check-in").
    case accent
    /// Something to fill in, check or change before going on; nothing failed ("Fill in to finalize: Procedure.",
    /// "Start this range at 10 or less").
    case warning
    /// Something to fix or know now ("Not saved", "iCloud is full").
    case attention
    /// Good news that needs no action.
    case info

    /// The mark's color; every one is 3:1 or more on the screen and on a card (`PaletteContrastTests`).
    var mark: Color {
        switch self {
        case .neutral: Palette.ink2
        case .accent: Palette.roseText
        case .warning: Palette.amberText
        case .attention: Palette.coralText
        case .info: Palette.sageText
        }
    }

    /// A status line's words: `ink2`; `amberText` for something still to do, `coralText` when something failed and
    /// `sageText` when something just worked.
    var text: Color {
        switch self {
        case .neutral, .accent: Palette.ink2
        case .warning, .attention, .info: mark
        }
    }
}
