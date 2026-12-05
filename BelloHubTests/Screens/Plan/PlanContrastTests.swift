//
//  PlanContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Every text and part of the Plan screen on what is really behind it (canvas v4, D178), in light and dark, with and
/// without Increase Contrast. The hero's words on the aurora are measured at its worst point in `ProContrastTests`;
/// the purchase button's label under its shine in `ShineContrastTests`.
@Suite("Plan contrast")
struct PlanContrastTests {
    private static func text(_ name: String, _ foreground: Color, on background: Color) -> ContrastPair {
        ContrastPair(name: name, foreground: foreground, background: background, minimum: 4.5)
    }

    private static func part(_ name: String, _ foreground: Color, on background: Color) -> ContrastPair {
        ContrastPair(name: name, foreground: foreground, background: background, minimum: 3)
    }

    static let texts: [ContrastPair] = [
        text("headline: ink on the page", Palette.ink, on: Palette.bg),
        text("benefit line: ink on the page", Palette.ink, on: Palette.bg),
        text("welcome's line under a benefit: ink2 on the page", Palette.ink2, on: Palette.bg),
        text("plan row name and price: ink on surface", Palette.ink, on: Palette.surface),
        text("plan row's second line and 'a year': ink2 on surface", Palette.ink2, on: Palette.surface),
        text("saving pill: roseDeepText on roseWash", Palette.roseDeepText, on: Palette.roseWash),
        text("trust line: ink2 on the page", Palette.ink2, on: Palette.bg),
        text("billing paragraph: ink2 on the page", Palette.ink2, on: Palette.bg),
        text("links: roseText on the page", Palette.roseText, on: Palette.bg),
        text("welcome title: ink on the page", Palette.ink, on: Palette.bg),
        text("welcome line: ink2 on the page", Palette.ink2, on: Palette.bg)
    ]

    static let parts: [ContrastPair] = [
        part("chosen row's round mark: selectionInk on surface", Palette.selectionInk, on: Palette.surface),
        part("empty round mark: fieldBorder on surface", Palette.fieldBorder, on: Palette.surface)
    ]

    @Test("Texts reach 4.5:1 and parts 3:1", arguments: Appearance.all)
    @MainActor
    func meetsAA(appearance: Appearance) {
        for pair in Self.texts + Self.parts {
            let ratio = pair.ratio(in: appearance)
            #expect(ratio >= pair.minimum, "\(pair.name) is \(ratio):1 in \(appearance.testDescription)")
        }
    }

    @Test("With Increase Contrast texts reach 7:1 and parts 4.5:1", arguments: [false, true])
    @MainActor
    func increasedContrastReachesEnhanced(isDark: Bool) {
        let increased = Appearance(isDark: isDark, isIncreasedContrast: true)
        for pair in Self.texts + Self.parts {
            let minimum = pair.minimum == 3 ? 4.5 : 7
            let ratio = pair.ratio(in: increased)
            #expect(ratio >= minimum, "\(pair.name) is \(ratio):1 in \(increased.testDescription)")
        }
    }
}
