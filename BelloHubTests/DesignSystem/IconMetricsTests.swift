//
//  IconMetricsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// Icons that grow with the text (accessibility-parity.md item 5).
@Suite("IconMetrics")
struct IconMetricsTests {
    @Test("At the default text size an icon keeps its own size", arguments: [11.0, 13, 15, 17, 20, 28, 44])
    func defaultSizeIsUnchanged(size: Double) {
        #expect(abs(IconMetrics.scaled(CGFloat(size), for: .large) - CGFloat(size)) < 0.01)
    }

    @Test("An icon grows with larger text and shrinks with smaller text")
    func followsDynamicType() {
        #expect(IconMetrics.scaled(17, for: .xxxLarge) > 17)
        #expect(IconMetrics.scaled(17, for: .accessibility1) > IconMetrics.scaled(17, for: .xxxLarge))
        #expect(IconMetrics.scaled(17, for: .xSmall) < 17)
    }

    @Test("It grows as body text does: a 17 pt icon matches 17 pt body text at AX2")
    func matchesBodyText() {
        let body = UIFontMetrics(forTextStyle: .body).scaledValue(
            for: 17, compatibleWith: UITraitCollection(preferredContentSizeCategory: .accessibilityMedium)
        )

        #expect(abs(IconMetrics.scaled(17, for: .accessibility2) - body) < 0.01)
    }

    @Test("Above AX3 the icon stops growing, so it still fits a 44 pt button",
          arguments: [DynamicTypeSize.accessibility4, .accessibility5])
    func capsAtAX3(size: DynamicTypeSize) {
        #expect(IconMetrics.scaled(17, for: size) == IconMetrics.scaled(17, for: .accessibility3))
        #expect(IconMetrics.scaled(17, for: size) < Spacing.touchTarget)
    }

    @Test("Each icon size scales like the text style closest to it")
    func textStyles() {
        #expect(IconMetrics.textStyle(for: 11) == .caption2)
        #expect(IconMetrics.textStyle(for: 13) == .footnote)
        #expect(IconMetrics.textStyle(for: 15) == .subheadline)
        #expect(IconMetrics.textStyle(for: 17) == .body)
        #expect(IconMetrics.textStyle(for: 20) == .title3)
        #expect(IconMetrics.textStyle(for: 44) == .largeTitle)
    }
}
