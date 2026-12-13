//
//  PaletteContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

@Suite("Palette contrast")
struct PaletteContrastTests {
    private static func text(_ name: String, _ foreground: Color, on background: Color, minimum: Double = 4.5)
        -> ContrastPair {
        ContrastPair(name: name, foreground: foreground, background: background, minimum: minimum)
    }

    /// Every text token on every surface it is allowed on, including the 2026-10-10 roles: the primary action, the
    /// selection pair and text on the brand card fills.
    static let textPairs: [ContrastPair] = [
        text("ink on bg", Palette.ink, on: Palette.bg),
        text("ink on surface", Palette.ink, on: Palette.surface),
        text("ink on sunken", Palette.ink, on: Palette.sunken),
        text("ink2 on bg", Palette.ink2, on: Palette.bg),
        text("ink2 on surface", Palette.ink2, on: Palette.surface),
        text("ink2 on sunken", Palette.ink2, on: Palette.sunken),
        text("onAction on action (primary button)", Palette.onAction, on: Palette.action),
        text("onDestructive on destructiveFill (final destructive confirmation)", Palette.onDestructive,
             on: Palette.destructiveFill),
        text("selectionInk on selectionFill (selected chip, day, option)", Palette.selectionInk,
             on: Palette.selectionFill),
        text("onBrandCard on sageFill", Palette.onBrandCard, on: Palette.sageFill),
        text("onBrandCard on peachFill", Palette.onBrandCard, on: Palette.peachFill),
        text("onBrandCard on roseFill", Palette.onBrandCard, on: Palette.roseFill),
        text("roseText on roseWash", Palette.roseText, on: Palette.roseWash),
        text("roseText on bg", Palette.roseText, on: Palette.bg),
        text("roseText on surface", Palette.roseText, on: Palette.surface),
        text("roseText on sunken (an unchosen card that is hers)", Palette.roseText, on: Palette.sunken),
        text("accent on bg", Palette.accent, on: Palette.bg),
        text("accent on surface", Palette.accent, on: Palette.surface),
        text("roseDeepText on roseWash", Palette.roseDeepText, on: Palette.roseWash),
        text("roseDeepText on roseDeepWash", Palette.roseDeepText, on: Palette.roseDeepWash),
        text("sageText on bg", Palette.sageText, on: Palette.bg),
        text("sageText on surface", Palette.sageText, on: Palette.surface),
        text("sageText on sageWash", Palette.sageText, on: Palette.sageWash),
        text("sageText on sageDeepWash", Palette.sageText, on: Palette.sageDeepWash),
        text("peachText on peachWash", Palette.peachText, on: Palette.peachWash),
        // What a field's place means (`FieldPlaceNotice`).
        text("ink on peachWash", Palette.ink, on: Palette.peachWash),
        text("ink2 on peachWash", Palette.ink2, on: Palette.peachWash),
        // A field she just made or filled in, marked on screen (10J, 14H, 14M).
        text("ink on roseWash", Palette.ink, on: Palette.roseWash),
        text("ink2 on roseWash", Palette.ink2, on: Palette.roseWash),
        text("coralText on roseWash", Palette.coralText, on: Palette.roseWash),
        text("amberText on amberBg", Palette.amberText, on: Palette.amberBg),
        text("amberText on bg", Palette.amberText, on: Palette.bg),
        text("amberText on surface", Palette.amberText, on: Palette.surface),
        text("coralText on bg", Palette.coralText, on: Palette.bg),
        text("coralText on surface", Palette.coralText, on: Palette.surface),
        text("coralText on coralBg", Palette.coralText, on: Palette.coralBg),
        text("neutralText on neutralWash", Palette.neutralText, on: Palette.neutralWash),
        text("StatusPalette.confirmed", StatusPalette.confirmed.foreground, on: StatusPalette.confirmed.background),
        text("StatusPalette.pending", StatusPalette.pending.foreground, on: StatusPalette.pending.background),
        text("StatusPalette.nextUp", StatusPalette.nextUp.foreground, on: StatusPalette.nextUp.background),
        text("StatusPalette.info", StatusPalette.info.foreground, on: StatusPalette.info.background),
        text("StatusPalette.completed", StatusPalette.completed.foreground, on: StatusPalette.completed.background),
        text("StatusPalette.finalized", StatusPalette.finalized.foreground, on: StatusPalette.finalized.background),
        text("StatusPalette.editable", StatusPalette.editable.foreground, on: StatusPalette.editable.background),
        text("StatusPalette.locked", StatusPalette.locked.foreground, on: StatusPalette.locked.background),
        text("StatusPalette.attention", StatusPalette.attention.foreground, on: StatusPalette.attention.background),
        text("StatusPalette.place", StatusPalette.place.foreground, on: StatusPalette.place.background)
    ]

    /// Parts of the interface and informative icons need 3:1 (WCAG 1.4.11). `ink3` is icons only.
    static let partPairs: [ContrastPair] = [
        text("ink3 icon on bg", Palette.ink3, on: Palette.bg, minimum: 3),
        text("ink3 icon on surface", Palette.ink3, on: Palette.surface, minimum: 3),
        text("fieldBorder on bg", Palette.fieldBorder, on: Palette.bg, minimum: 3),
        text("fieldBorder on surface", Palette.fieldBorder, on: Palette.surface, minimum: 3),
        text("fieldBorder on sunken (input fill)", Palette.fieldBorder, on: Palette.sunken, minimum: 3),
        // The "No price" chip's edge (`StatusChip.valueMissing`), on every surface a row sits on.
        text("amberEdge (chip edge) on bg", Palette.amberEdge, on: Palette.bg, minimum: 3),
        text("amberEdge on surface", Palette.amberEdge, on: Palette.surface, minimum: 3),
        text("amberEdge on sunken", Palette.amberEdge, on: Palette.sunken, minimum: 3),
        text("sage (switch track, success) on bg", Palette.sage, on: Palette.bg, minimum: 3),
        text("sage on surface", Palette.sage, on: Palette.surface, minimum: 3),
        // Filled progress sits on the page; the light orange is the tightest point (3.5:1). Selected outlines use
        // `selectionInk`, never the action fill.
        text("action (filled progress) on bg", Palette.action, on: Palette.bg, minimum: 3),
        text("selectionInk ring on bg", Palette.selectionInk, on: Palette.bg, minimum: 3),
        text("selectionInk ring on surface", Palette.selectionInk, on: Palette.surface, minimum: 3)
    ]

    @Test("Every text pair reaches 4.5:1 in every appearance", arguments: Appearance.all)
    @MainActor
    func textPairsMeetAA(appearance: Appearance) {
        for pair in Self.textPairs {
            let ratio = pair.ratio(in: appearance)
            #expect(ratio >= pair.minimum, "\(pair.name) is \(ratio):1 in \(appearance.testDescription)")
        }
    }

    @Test("Every UI part and informative icon reaches 3:1 in every appearance", arguments: Appearance.all)
    @MainActor
    func partPairsMeetNonTextContrast(appearance: Appearance) {
        for pair in Self.partPairs {
            let ratio = pair.ratio(in: appearance)
            #expect(ratio >= pair.minimum, "\(pair.name) is \(ratio):1 in \(appearance.testDescription)")
        }
    }

    /// With Increase Contrast the palette goes beyond AA (WCAG 1.4.6, accessibility-excellence.md section 2.2): every
    /// text pair reaches 7:1 and every part and icon 4.5:1 (the large-text level), so the setting buys real comfort.
    @Test("With Increase Contrast every text pair reaches 7:1 and every part 4.5:1", arguments: [false, true])
    @MainActor
    func increasedContrastReachesEnhanced(isDark: Bool) {
        let increased = Appearance(isDark: isDark, isIncreasedContrast: true)

        for pair in Self.textPairs {
            let ratio = pair.ratio(in: increased)
            #expect(ratio >= 7, "\(pair.name) is \(ratio):1 in \(increased.testDescription), enhanced needs 7:1")
        }
        for pair in Self.partPairs {
            let ratio = pair.ratio(in: increased)
            #expect(ratio >= 4.5, "\(pair.name) is \(ratio):1 in \(increased.testDescription), enhanced needs 4.5:1")
        }
    }

    @Test("Increase Contrast never lowers a ratio", arguments: [false, true])
    @MainActor
    func increasedContrastIsNeverWorse(isDark: Bool) {
        let normal = Appearance(isDark: isDark, isIncreasedContrast: false)
        let increased = Appearance(isDark: isDark, isIncreasedContrast: true)

        for pair in Self.textPairs + Self.partPairs {
            #expect(
                pair.ratio(in: increased) >= pair.ratio(in: normal) - 0.001,
                "\(pair.name) got worse with Increase Contrast (\(isDark ? "dark" : "light"))"
            )
        }
    }
}
