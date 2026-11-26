//
//  StatusStyle.swift
//  BelloHub
//

import SwiftUI

/// Foreground, background and dot color of a status chip, and the symbol that stands in for the dot with
/// Differentiate Without Color. Always paired with a word, never color alone.
struct StatusStyle {
    let foreground: Color
    let background: Color
    let dot: Color
    /// A shape per status (check, clock, arrow, warning), so the state survives without its color: shown instead of
    /// the dot when Differentiate Without Color is on. Every status has its own (`StatusPaletteTests`).
    let symbol: Icon
}
