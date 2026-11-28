//
//  StatusPalette.swift
//  BelloHub
//

import SwiftUI

/// Area-specific colors for appointment and client status, kept out of `Palette` so the core
/// tokens stay small.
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
        ("confirmed", confirmed), ("pending", pending), ("nextUp", nextUp), ("completed", completed),
        ("attention", attention), ("place", place)
    ]
}
