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
        ContrastPair(name: "message on the pill", foreground: ToastPalette.ink, background: ToastPalette.fill,
                     minimum: 4.5),
        ContrastPair(name: "button label on its capsule", foreground: ToastPalette.onAction,
                     background: ToastPalette.action, minimum: 4.5),
        ContrastPair(name: "button capsule on the pill", foreground: ToastPalette.action, background: ToastPalette.fill,
                     minimum: 3),
        ContrastPair(name: "spinner on the pill", foreground: ToastPalette.action, background: ToastPalette.fill,
                     minimum: 3),
        ContrastPair(name: "done disc on the pill", foreground: ToastPalette.doneDisc, background: ToastPalette.fill,
                     minimum: 3),
        ContrastPair(name: "waiting disc on the pill", foreground: ToastPalette.waitingDisc,
                     background: ToastPalette.fill, minimum: 3),
        ContrastPair(name: "problem disc on the pill", foreground: ToastPalette.problemDisc,
                     background: ToastPalette.fill, minimum: 3),
        ContrastPair(name: "glyph on the done disc", foreground: ToastPalette.glyph, background: ToastPalette.doneDisc,
                     minimum: 3),
        ContrastPair(name: "glyph on the waiting disc", foreground: ToastPalette.glyph,
                     background: ToastPalette.waitingDisc, minimum: 3),
        ContrastPair(name: "glyph on the problem disc", foreground: ToastPalette.glyph,
                     background: ToastPalette.problemDisc, minimum: 3),
        ContrastPair(name: "rim on the page", foreground: ToastPalette.rim, background: Palette.bg, minimum: 3),
        ContrastPair(name: "rim on a card", foreground: ToastPalette.rim, background: Palette.surface, minimum: 3),
        ContrastPair(name: "rim on a well", foreground: ToastPalette.rim, background: Palette.sunken, minimum: 3),
        ContrastPair(name: "rim on the hero", foreground: ToastPalette.rim, background: HeroPalette.gradientStart,
                     minimum: 3),
        ContrastPair(name: "rim on a photo or the camera", foreground: ToastPalette.rim, background: .black,
                     minimum: 3)
    ]

    @Test("Every toast pair reaches its minimum in every appearance", arguments: Appearance.all)
    @MainActor
    func pairsMeetTheirMinimum(appearance: Appearance) {
        for pair in Self.pairs {
            let ratio = pair.ratio(in: appearance)
            #expect(ratio >= pair.minimum, "\(pair.name) is \(ratio):1 in \(appearance.testDescription)")
        }
    }
}
