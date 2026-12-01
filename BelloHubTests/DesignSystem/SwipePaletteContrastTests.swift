//
//  SwipePaletteContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

@Suite("Swipe palette contrast")
struct SwipePaletteContrastTests {
    /// The system's white title and icon on every swipe fill the app uses.
    static let pairs: [ContrastPair] = [
        ("primary", SwipePalette.primary), ("positive", SwipePalette.positive), ("calm", SwipePalette.calm),
        ("neutral", SwipePalette.neutral), ("destructive", SwipePalette.destructive)
    ].map { ContrastPair(name: "white on \($0.0)", foreground: SwipePalette.label, background: $0.1, minimum: 4.5) }

    @Test("White reaches 4.5:1 on every swipe fill in every appearance", arguments: Appearance.all)
    @MainActor
    func whiteLabelMeetsAA(appearance: Appearance) {
        for pair in Self.pairs {
            let ratio = pair.ratio(in: appearance)
            #expect(ratio >= pair.minimum, "\(pair.name) is \(ratio):1 in \(appearance.testDescription)")
        }
    }

    @Test("With Increase Contrast white reaches 7:1 on every swipe fill", arguments: [false, true])
    @MainActor
    func increasedContrastReachesEnhanced(isDark: Bool) {
        let increased = Appearance(isDark: isDark, isIncreasedContrast: true)
        for pair in Self.pairs {
            let ratio = pair.ratio(in: increased)
            #expect(ratio >= 7, "\(pair.name) is \(ratio):1 in \(increased.testDescription)")
        }
    }
}
