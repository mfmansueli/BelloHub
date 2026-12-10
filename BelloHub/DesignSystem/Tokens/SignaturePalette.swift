//
//  SignaturePalette.swift
//  BelloHub
//

import SwiftUI

/// The signature's paper (client mode, F9e-assinar, D241): always light with dark ink, in light and dark mode, because
/// the signature is kept as dark strokes on a clear picture (`SignatureImageRenderer`) and shows on this paper
/// wherever it appears (the pad, its thumbnail). Ink on paper is above 15:1; the guide line is a UI part (3:1 and up).
enum SignaturePalette {
    static let paper = Palette.ivory
    static let ink = Color(hex: 0x141414)
    /// The line she signs on and the pad's edge.
    static let guide = Color(hex: 0x7A7A77)
    /// The name under the line and the hint on the paper.
    static let caption = Color(hex: 0x4A4A48)
}
