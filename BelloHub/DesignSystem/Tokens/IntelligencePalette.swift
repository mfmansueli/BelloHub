//
//  IntelligencePalette.swift
//  BelloHub
//

import SwiftUI

/// The colors of the Apple Intelligence door (D189, canvas formularios-refino 1 and 8): the hero's colors (agenda
/// blue, violet, forms rose, brand orange) as a light that turns along the button's border, and the same four on the
/// words "Apple Intelligence". Each one, and every blend between two neighbours on the turning border, reads 3:1 on
/// the button's surface as an edge and 4.5:1 as text, in light and dark (`IntelligenceContrastTests` measures the
/// weakest point of the ring, not the stops only). Never Apple's logo or symbol: the name shows in text only.
enum IntelligencePalette {
    static let blue = Color(light: 0x1F4FA3, dark: 0x8DB2FF)
    static let violet = Color(light: 0x6A35A0, dark: 0xC6A4FF)
    static let rose = Color(light: 0xA1246B, dark: 0xFF9BCB)
    static let orange = Color(light: 0xC2410C, dark: 0xFFA478)

    /// In the order the light turns; the ring closes from the last back to the first.
    static let colors = [blue, violet, rose, orange]
    /// The soft glow around the button while the light turns.
    static let glow = Color(light: 0x6A35A0, dark: 0x8B5CF6).opacity(0.22)
}
