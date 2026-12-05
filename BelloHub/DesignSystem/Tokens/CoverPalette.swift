//
//  CoverPalette.swift
//  BelloHub
//

import SwiftUI

/// The shade that keeps words readable on a photo cover, dark in both appearances. Measured over a white photo, the
/// worst one, with the words in `PhotoOverlayPalette.ink` (`CoverContrastTests`).
enum CoverPalette {
    static let shade = Color(hex: 0x0E0E0E)
    /// Behind the words.
    static let wordsOpacity = 0.72
    /// Behind the status bar and the bar's buttons, at the very top.
    static let barOpacity = 0.3
    /// How far above the words their shade starts, and how tall the bar's shade is.
    static let rise: CGFloat = 110
}
