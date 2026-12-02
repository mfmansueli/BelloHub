//
//  PhotoKindBadgeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// The kind over a photo's corner, measured on the worst photo under it: a white one for its white word (the scrim is
/// at its lightest), and any darker one only adds contrast.
@MainActor
@Suite("PhotoKindBadge")
struct PhotoKindBadgeTests {
    /// The scrim over a photo of one gray, as one solid colour.
    private func blended(over photo: CGFloat, in appearance: Appearance) -> UIColor {
        var (white, alpha) = (CGFloat(0), CGFloat(0))
        UIColor(PhotoKindBadge.scrim).resolvedColor(with: appearance.traits).getWhite(&white, alpha: &alpha)
        return UIColor(white: white * alpha + photo * (1 - alpha), alpha: 1)
    }

    private func ratio(over photo: CGFloat, in appearance: Appearance) -> Double {
        ContrastRatio.between(
            UIColor(PhotoKindBadge.label).resolvedColor(with: appearance.traits), blended(over: photo, in: appearance)
        )
    }

    @Test("The word keeps 4.5:1 on a white, a skin-toned and a black photo", arguments: Appearance.all)
    func word(appearance: Appearance) {
        for photo in [CGFloat(1), 0.75, 0] {
            let found = ratio(over: photo, in: appearance)
            #expect(found >= 4.5, "\(found):1 over \(photo) in \(appearance.testDescription)")
        }
    }

    @Test("With Increase Contrast the word keeps 7:1 on a white photo", arguments: [false, true])
    func increased(isDark: Bool) {
        #expect(ratio(over: 1, in: Appearance(isDark: isDark, isIncreasedContrast: true)) >= 7)
    }
}
