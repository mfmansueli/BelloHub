//
//  EmptyArtPalette.swift
//  BelloHub
//

import SwiftUI

/// The brand art of an empty screen (MR-R9, CV-DO3): three soft orbs, orange, violet and pink, each a radial gradient
/// from its light center to its color (`EmptyStateArt`). Decorative, never behind text, so no contrast pair. The
/// canvas's own colors, the same in both appearances.
enum EmptyArtPalette {
    /// One orb: its light center and its color at the edge.
    struct Orb: Sendable {
        let center: Color
        let edge: Color
    }

    static let orange = Orb(center: Color(hex: 0xFFB08A), edge: Color(hex: 0xFF6B33))
    static let violet = Orb(center: Color(hex: 0xE3D2FF), edge: Color(hex: 0x8C6BE0))
    static let pink = Orb(center: Color(hex: 0xFFD0E6), edge: Color(hex: 0xE0559A))
}
