//
//  PhotoOverlayPalette.swift
//  BelloHub
//

import SwiftUI

/// Words, chips and marks drawn over a photo, on the dark shade of `CoverPalette`. Fixed in both appearances: a photo
/// does not change with the theme, so neither does what sits on it. Kept apart from `HeroPalette`, whose light coloring
/// is blue and purple (D192), so a change to the hero never reaches a photo (`CoverContrastTests`).
enum PhotoOverlayPalette {
    /// Words and marks on the shade.
    static let ink = Color(hex: 0xFFFFFF)
    /// A chip's fill on the shade (a lighter graphite).
    static let raised = Color(hex: 0x3A3A3A)
    /// A chip's edge: 3:1 on its own fill.
    static let raisedEdge = Color(hex: 0xA6A6A3)
}
