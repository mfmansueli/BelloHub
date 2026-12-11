//
//  StatusPalette.swift
//  BelloHub
//

import SwiftUI

/// Area-specific colors for appointment and client status, kept out of `Palette` so the core tokens stay small. One
/// tone table for every status of the app (D140b, DESIGN.md "Status tones"): finished is `completed` (neutral), a
/// finalized record is `finalized` (green, with its check) and a closed one `locked`, one she can still change
/// ("Editable until") `editable` (neutral), another window still open `info`, what waits for her is `pending`
/// (warning), what went wrong or was lost is `attention` (critical), and a good outcome is `confirmed`.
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
    /// Something still open for a while, with nothing to do about it yet: a form link sent. The slate `peach` family.
    static let info = StatusStyle(
        foreground: Palette.peachText, background: Palette.peachWash, dot: Palette.peach, symbol: .info
    )
    /// A record she can still change for some hours ("Editable until 17:20 tomorrow"): a quiet gray fact beside the
    /// green "Finalized" (10Q, 10V, 13E). The grays are `completed`'s; only the symbol differs.
    static let editable = StatusStyle(
        foreground: Palette.neutralText, background: Palette.neutralWash, dot: Palette.ink3, symbol: .info
    )
    static let completed = StatusStyle(
        foreground: Palette.neutralText, background: Palette.neutralWash, dot: Palette.ink3, symbol: .check
    )
    /// A visit's record is done (10Q, 10V): the green of a good outcome with its check always shown, as drawn. It and
    /// `locked` lead with their symbol, never a dot, so they are not among the dots `all` keeps apart.
    static let finalized = StatusStyle(
        foreground: Palette.sageText, background: Palette.sageWash, dot: Palette.sage, symbol: .check,
        leadsWithSymbol: true
    )
    /// Its 24 hours are over (14O): only a correction changes it.
    static let locked = StatusStyle(
        foreground: Palette.neutralText, background: Palette.neutralWash, dot: Palette.ink3, symbol: .lock,
        leadsWithSymbol: true
    )
    static let attention = StatusStyle(
        foreground: Palette.coralText, background: Palette.coralBg, dot: Palette.coralText, symbol: .alert
    )
    /// Something there that waits for its value (D256: a service, an option or a readiness row with no price): amber,
    /// never coral (it is unfinished, not broken), the attention symbol always leading and the amber edge, so the chip
    /// keeps its shape on a dark row. Not a status dot, so not in `all`.
    static let valueMissing = StatusStyle(
        foreground: Palette.amberText, background: Palette.amberBg, dot: Palette.amberText, symbol: .attention,
        leadsWithSymbol: true, edge: Palette.amberEdge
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
