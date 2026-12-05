//
//  ButtonContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Every label of the four button levels (D107, BTN-1) on what is really behind it, with and without Increase Contrast.
/// The glass levels let the page show through, so their label is measured on the page and on a card (the two surfaces
/// a button sits on); with Reduce Transparency they turn into the opaque fills `BelloButtonStyle.SolidStyle` draws.
@Suite("Button contrast")
struct ButtonContrastTests {
    private static func pair(_ name: String, _ foreground: Color, on background: Color, minimum: Double = 4.5)
        -> ContrastPair {
        ContrastPair(name: name, foreground: foreground, background: background, minimum: minimum)
    }

    static let labelPairs: [ContrastPair] = [
        pair("primary: onAction on the action tint", Palette.onAction, on: Palette.action),
        pair("secondary: ink on glass over the page", Palette.ink, on: Palette.bg),
        pair("secondary: ink on glass over a card", Palette.ink, on: Palette.surface),
        pair("tertiary: roseText on the page", Palette.roseText, on: Palette.bg),
        pair("tertiary: roseText on a card", Palette.roseText, on: Palette.surface),
        pair("destructive: coralText on glass over the page", Palette.coralText, on: Palette.bg),
        pair("destructive: coralText on glass over a card", Palette.coralText, on: Palette.surface),
        pair("destructive confirmation: onDestructive on destructiveFill", Palette.onDestructive,
             on: Palette.destructiveFill),
        pair("attention: amberText on the amber tint", Palette.amberText, on: Palette.amberBg),
        pair("on hero: hero ink on the solid hero button", HeroPalette.ink, on: HeroPalette.raised),
        pair("on hero: hero ink on dark glass over the hero", HeroPalette.ink, on: HeroPalette.gradientStart)
    ]

    /// The edge of a surface-colored solid button (Reduce Transparency) against the page and a card.
    static let edgePairs: [ContrastPair] = [
        pair("solid secondary edge on the page", Palette.fieldBorder, on: Palette.bg, minimum: 3),
        pair("solid secondary edge on a card", Palette.fieldBorder, on: Palette.surface, minimum: 3)
    ]

    @Test("Every button label reaches 4.5:1 and every solid edge 3:1", arguments: Appearance.all)
    @MainActor
    func labelsMeetAA(appearance: Appearance) {
        for pair in Self.labelPairs + Self.edgePairs {
            let ratio = pair.ratio(in: appearance)
            #expect(ratio >= pair.minimum, "\(pair.name) is \(ratio):1 in \(appearance.testDescription)")
        }
    }

    @Test("With Increase Contrast every button label reaches 7:1", arguments: [false, true])
    @MainActor
    func increasedContrastReachesEnhanced(isDark: Bool) {
        let increased = Appearance(isDark: isDark, isIncreasedContrast: true)
        for pair in Self.labelPairs {
            let ratio = pair.ratio(in: increased)
            #expect(ratio >= 7, "\(pair.name) is \(ratio):1 in \(increased.testDescription), enhanced needs 7:1")
        }
    }
}
