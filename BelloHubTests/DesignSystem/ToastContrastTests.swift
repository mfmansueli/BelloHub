//
//  ToastContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The toast is opaque so these pairs hold over glass, photos and the hero alike (docs/plans/toasts.md section 1.14),
/// measured in the four appearances.
@Suite("Toast contrast")
struct ToastContrastTests {
    static let pairs: [ContrastPair] = [
        ContrastPair(name: "message and button on the pill", foreground: ToastPalette.ink,
                     background: ToastPalette.fill, minimum: 4.5),
        ContrastPair(name: "spinner on the pill", foreground: ToastPalette.action, background: ToastPalette.fill,
                     minimum: 3),
        ContrastPair(name: "waiting disc on the pill", foreground: ToastPalette.waitingDisc,
                     background: ToastPalette.fill, minimum: 3),
        ContrastPair(name: "problem disc on the pill", foreground: ToastPalette.problemDisc,
                     background: ToastPalette.fill, minimum: 3),
        ContrastPair(name: "glyph on the waiting disc", foreground: ToastPalette.glyph,
                     background: ToastPalette.waitingDisc, minimum: 3),
        ContrastPair(name: "glyph on the problem disc", foreground: ToastPalette.glyph,
                     background: ToastPalette.problemDisc, minimum: 3),
        ContrastPair(name: "rim on the page", foreground: ToastPalette.rim, background: Palette.bg, minimum: 3),
        ContrastPair(name: "rim on a card", foreground: ToastPalette.rim, background: Palette.surface, minimum: 3),
        ContrastPair(name: "rim on a well", foreground: ToastPalette.rim, background: Palette.sunken, minimum: 3),
        ContrastPair(name: "rim on a photo or the camera", foreground: ToastPalette.rim, background: .black,
                     minimum: 3)
    ]

    /// The rim on the graphite hero of dark mode. The light hero is blue and purple (D192), and the rim there is under
    /// 3:1; nothing on the hero changed for it, because the toast says what it is with its own words (12:1 on its fill)
    /// and sits near the bottom of the screen, where no hero is. If the toast ever needs a 3:1 edge over the light
    /// hero, the rim has to change for every page (no single gray clears both the ivory page and the blue).
    static let darkHeroPair = ContrastPair(
        name: "rim on the dark hero", foreground: ToastPalette.rim, background: HeroPalette.gradientStart, minimum: 3
    )

    @Test("The rim reaches 3:1 on the dark hero", arguments: Appearance.all.filter(\.isDark))
    @MainActor
    func rimOnTheDarkHero(appearance: Appearance) {
        let ratio = Self.darkHeroPair.ratio(in: appearance)
        #expect(ratio >= 3, "\(Self.darkHeroPair.name) is \(ratio):1 in \(appearance.testDescription)")
    }

    @Test("Every toast pair reaches its minimum in every appearance", arguments: Appearance.all)
    @MainActor
    func pairsMeetTheirMinimum(appearance: Appearance) {
        for pair in Self.pairs {
            let ratio = pair.ratio(in: appearance)
            #expect(ratio >= pair.minimum, "\(pair.name) is \(ratio):1 in \(appearance.testDescription)")
        }
    }
}
