//
//  PostPalette.swift
//  BelloHub
//

import SwiftUI

/// The colors of the picture she publishes (D143j). They belong to the post and not to the interface: the same in light
/// and dark, with Increase Contrast or without, because other people see the picture on their own phones. Every pair is
/// measured in `PostPaletteContrastTests`, the ones over a photo on the worst photo there can be.
struct PostPalette: Equatable, Sendable {
    let paper: Color
    let ink: Color
    /// Her name, the mark's words and the line under the title.
    let ink2: Color

    static let light = PostPalette(
        paper: Color(hex: 0xF4F1EC), ink: Color(hex: 0x141414), ink2: Color(hex: 0x5A5A58)
    )
    static let dark = PostPalette(
        paper: Color(hex: 0x121212), ink: Color(hex: 0xF5F5F4), ink2: Color(hex: 0xABABA8)
    )

    // MARK: Over a photo

    static let label = Color(hex: 0xF4F1EC)
    static let labelInk = Color(hex: 0x141414)
    /// Behind the page number and the swipe hint.
    static let scrim = Color(uiColor: UIColor(hex: 0x141414).withAlphaComponent(scrimOpacity))
    static let scrimInk = Color(hex: 0xFFFFFF)
    static let divider = Color(hex: 0xFFFFFF)
    /// The stroke while her finger draws it; lifted, the photo is blurred there instead.
    static let brush = Color(uiColor: UIColor(hex: 0xFFFFFF).withAlphaComponent(0.7))

    static let scrimOpacity: CGFloat = 0.72
}
