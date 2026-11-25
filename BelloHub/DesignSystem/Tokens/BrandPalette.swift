//
//  BrandPalette.swift
//  BelloHub
//

import SwiftUI

/// The colors of the official app icon (`SupportFiles/BelloHub.icon`: an orange background with the ivory "b" and its
/// sage relief), for the mark drawn inside the app (`BrandMark`). They are the logo's own and never follow the
/// interface palette: the mark on the lock screen must be the icon she taps on the home screen. Change them only
/// together with the icon.
enum BrandPalette {
    /// The icon's background: the brand orange in every appearance. The icon declares a dark appearance with the same
    /// orange, because without one iOS draws its own near-black tile in dark (owner, 2026-11-25: always orange).
    static let tile = Color(hex: 0xE84A10)
    /// The ivory "b" (`Front.png`), measured against the tile in `BrandMarkContrastTests`.
    static let letter = Color(hex: 0xFAF5EB)
}
