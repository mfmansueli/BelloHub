//
//  CoverContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// The words of a photo cover (C1) on a white and on a black photo under the cover's shade, where the shade is full and
/// where, in dark, both the photo and the shade are ending.
@MainActor
@Suite("Cover contrast")
struct CoverContrastTests {
    private func shaded(_ photo: CGFloat) -> UIColor {
        var (red, green, blue, alpha) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        UIColor(CoverPalette.shade).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        let shade = CGFloat(CoverPalette.wordsOpacity)
        func mix(_ part: CGFloat) -> CGFloat { part * shade + photo * (1 - shade) }
        return UIColor(red: mix(red), green: mix(green), blue: mix(blue), alpha: 1)
    }

    @Test("White words read on a white and on a black photo, also with Increase Contrast (7:1)",
          arguments: [CGFloat(0), 0.5, 1])
    func words(photo: CGFloat) {
        let ratio = ContrastRatio.between(UIColor(PhotoOverlayPalette.ink), shaded(photo))
        #expect(ratio >= 7, "\(ratio):1 on a photo of \(photo)")
    }

    @Test("A chip's words and edge read on its own fill")
    func chips() {
        #expect(ContrastRatio.between(UIColor(PhotoOverlayPalette.ink), UIColor(PhotoOverlayPalette.raised)) >= 7)
        #expect(ContrastRatio.between(UIColor(PhotoOverlayPalette.raisedEdge), UIColor(PhotoOverlayPalette.raised)) >= 3)
    }

    @Test("Chips on the mist read on their own fill", arguments: Appearance.all)
    func mistChips(appearance: Appearance) {
        let pair = ContrastPair(name: "ink on roundFill", foreground: Palette.ink, background: Palette.roundFill,
                                minimum: 7)
        #expect(pair.ratio(in: appearance) >= pair.minimum)
    }
}
