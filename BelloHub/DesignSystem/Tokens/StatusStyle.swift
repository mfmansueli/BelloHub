//
//  StatusStyle.swift
//  BelloHub
//

import SwiftUI

/// Foreground, background and dot color of a status chip, and the symbol that stands in for the dot with
/// Differentiate Without Color (or always, for a chip that is not a status). Always paired with a word, never color
/// alone.
struct StatusStyle {
    let foreground: Color
    let background: Color
    let dot: Color
    /// A shape per status (check, clock, arrow, warning), so the state survives without its color: shown instead of
    /// the dot when Differentiate Without Color is on. Every status has its own (`StatusPaletteTests`).
    let symbol: Icon
    /// The symbol always leads instead of the dot: a chip that says where or what (D116 "Home visit"), not how a visit
    /// stands, so it never looks like one of the status dots.
    var leadsWithSymbol = false
    /// A 1 pt edge around the capsule, for a chip whose fill alone does not stand out on a dark row (the amber "No
    /// price", whose fill stands at 1.4:1 there). Measured by `PaletteContrastTests`.
    var edge: Color?
}
