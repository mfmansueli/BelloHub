//
//  PlanContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Every text and part of the Plan screen on what is really behind it (2026-11-29 redesign), in light and dark, with
/// and without Increase Contrast. The hero's texts and ring are measured on the hero's worst points in
/// `HeroContrastTests`; the purchase button's label under its shine in `ShineContrastTests`.
@Suite("Plan contrast")
struct PlanContrastTests {
    private static func text(_ name: String, _ foreground: Color, on background: Color) -> ContrastPair {
        ContrastPair(name: name, foreground: foreground, background: background, minimum: 4.5)
    }

    private static func part(_ name: String, _ foreground: Color, on background: Color) -> ContrastPair {
        ContrastPair(name: name, foreground: foreground, background: background, minimum: 3)
    }

    static let texts: [ContrastPair] = [
        text("paywall title: ink on the page", Palette.ink, on: Palette.bg),
        text("paywall message: ink2 on the page", Palette.ink2, on: Palette.bg),
        text("included line: ink on the page", Palette.ink, on: Palette.bg),
        text("chosen tile name and price: ink on surface", Palette.ink, on: Palette.surface),
        text("other tile name and price: ink on sunken", Palette.ink, on: Palette.sunken),
        text("chosen tile 'a month': ink2 on surface", Palette.ink2, on: Palette.surface),
        text("other tile 'a year': ink2 on sunken", Palette.ink2, on: Palette.sunken),
        text("saving tab: onAction on action", Palette.onAction, on: Palette.action),
        text("'Both include everything': ink2 on the page", Palette.ink2, on: Palette.bg),
        text("billing paragraph: ink2 on the page", Palette.ink2, on: Palette.bg),
        text("links: roseText on the page", Palette.roseText, on: Palette.bg)
    ]

    static let parts: [ContrastPair] = [
        part("included check: sageText on the page", Palette.sageText, on: Palette.bg),
        part("chosen tile outline against the page", Palette.action, on: Palette.bg),
        part("chosen tile outline against its surface", Palette.action, on: Palette.surface),
        part("filled check: onAction on action", Palette.onAction, on: Palette.action),
        part("empty check circle: fieldBorder on sunken", Palette.fieldBorder, on: Palette.sunken),
        part("saving tab against the page", Palette.action, on: Palette.bg)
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
