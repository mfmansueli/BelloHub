//
//  StatusPalette.swift
//  BelloHub
//

import SwiftUI

/// Area-specific colors for appointment and client status, kept out of `Palette` so the core
/// tokens stay small. One tone table for every status of the app (D140b, DESIGN.md "Status tones"): finished or
/// locked is `completed` (neutral), a window still open ("Editable until") is `info`, what waits for her is
/// `pending` (warning), what went wrong or was lost is `attention` (critical), and a good outcome is `confirmed`.
enum StatusPalette {
    static let confirmed = StatusStyle(
        foreground: Palette.sageText, background: Palette.sageWash, dot: Palette.sage, symbol: .checkCircle
    )
    static let pending = StatusStyle(
        foreground: Palette.amberText, background: Palette.amberBg, dot: Palette.amberText, symbol: .clock
    )
    static let nextUp = StatusStyle(
        foreground: Palette.roseDeepText, background: Palette.roseWash, dot: Palette.rose, symbol: .nextUp
    )
    /// Something still open for a while, with nothing to do about it yet: "Editable until tomorrow, 16:42" (D140b).
    /// The slate `peach` family, as the approved prototype draws it.
    static let info = StatusStyle(
        foreground: Palette.peachText, background: Palette.peachWash, dot: Palette.peach, symbol: .info
    )
    static let completed = StatusStyle(
        foreground: Palette.neutralText, background: Palette.neutralWash, dot: Palette.ink3, symbol: .check
    )
    static let attention = StatusStyle(
        foreground: Palette.coralText, background: Palette.coralBg, dot: Palette.coralText, symbol: .alert
    )
    /// Where a visit happens, not how it stands (D116 "Home visit"): the slate family and the house in place of the
    /// dot, so it never reads as a status.
    static let place = StatusStyle(
        foreground: Palette.peachText, background: Palette.peachWash, dot: Palette.peachText, symbol: .home,
        leadsWithSymbol: true
    )

    /// Every status style, for the tests that keep their symbols apart and measure their colors.
    static let all: [(name: String, style: StatusStyle)] = [
        ("confirmed", confirmed), ("pending", pending), ("nextUp", nextUp), ("info", info), ("completed", completed),
        ("attention", attention), ("place", place)
    ]
}
