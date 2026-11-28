//
//  FramingPaletteContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// The Move and scale step (PHOTO-2): the title, the toolbar and the circle's ring sit on the dimmed photo. The worst
/// point is a white photo under the scrim (the lightest the dimmed area can be), so the scrim is blended over white
/// and the white text and ring are measured on it (CLAUDE.md section 5: the worst point, not the average).
@MainActor
@Suite("FramingPalette contrast")
struct FramingPaletteContrastTests {
    /// The scrim over a white photo, as one solid colour.
    private func dimmedWhite(in appearance: Appearance) -> UIColor {
        var (white, alpha) = (CGFloat(0), CGFloat(0))
        UIColor(FramingPalette.scrim).resolvedColor(with: appearance.traits).getWhite(&white, alpha: &alpha)
        let mixed = white * alpha + 1 * (1 - alpha)
        return UIColor(white: mixed, alpha: 1)
    }

    private func ratio(_ colour: Color, onDimmedWhiteIn appearance: Appearance) -> Double {
        ContrastRatio.between(UIColor(colour).resolvedColor(with: appearance.traits), dimmedWhite(in: appearance))
    }

    @Test("White text keeps 4.5:1 and the ring 3:1 on the dimmed area over a white photo", arguments: Appearance.all)
    func textAndRing(appearance: Appearance) {
        let text = ratio(FramingPalette.label, onDimmedWhiteIn: appearance)
        let ring = ratio(FramingPalette.ring, onDimmedWhiteIn: appearance)

        #expect(text >= 4.5, "text is \(text):1 in \(appearance.testDescription)")
        #expect(ring >= 3, "ring is \(ring):1 in \(appearance.testDescription)")
    }

    @Test("With Increase Contrast the dimmed area keeps white text at 7:1", arguments: [false, true])
    func increasedContrast(isDark: Bool) {
        let increased = Appearance(isDark: isDark, isIncreasedContrast: true)

        let text = ratio(FramingPalette.label, onDimmedWhiteIn: increased)

        #expect(text >= 7, "text is \(text):1 in \(increased.testDescription)")
    }

    @Test("The ring shows on the darkest photo too, where the scrim adds nothing")
    func ringOnBlack() {
        let ring = ContrastRatio.between(UIColor(FramingPalette.ring), UIColor(FramingPalette.surround))

        #expect(ring >= 3)
    }
}
