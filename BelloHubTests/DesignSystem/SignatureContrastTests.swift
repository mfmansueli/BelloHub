//
//  SignatureContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// The signature's paper (D241) is the same in light, dark and Increase Contrast, so one measure covers all of them:
/// the strokes and the name under the line are text (4.5:1), the line and the pad's edge are UI parts (3:1).
@Suite("Signature contrast")
struct SignatureContrastTests {
    private func ratio(_ color: Color) -> Double {
        ContrastRatio.between(UIColor(color), UIColor(SignaturePalette.paper))
    }

    @Test("Ink and caption read on the paper; the guide line is seen")
    func paperPairs() {
        #expect(ratio(SignaturePalette.ink) >= 4.5)
        #expect(ratio(SignaturePalette.caption) >= 4.5)
        #expect(ratio(SignaturePalette.guide) >= 3)
    }
}
