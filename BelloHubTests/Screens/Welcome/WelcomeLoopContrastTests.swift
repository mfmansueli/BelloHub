//
//  WelcomeLoopContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// Every word of the welcome loop (D194) on what is actually behind it (CLAUDE.md section 5): the caption and the
/// headline on the welcome's mist at its worst point are `MistContrastTests`' ink; here, the stage's words on their
/// cards, chips and bars, and the words on the illustrated skin measured over its lightest point, never the average.
@MainActor
@Suite("Welcome loop contrast")
struct WelcomeLoopContrastTests {
    @Test("The stage's words read on their own surfaces", arguments: Appearance.all)
    func stageWords(appearance: Appearance) {
        let minimum = 4.5
        let pairs = [
            ContrastPair(name: "ink on the card", foreground: Palette.ink, background: Palette.surface,
                         minimum: minimum),
            ContrastPair(name: "ink2 on the card", foreground: Palette.ink2, background: Palette.surface,
                         minimum: minimum),
            ContrastPair(name: "ink2 on her page", foreground: Palette.ink2, background: Palette.bg, minimum: minimum),
            ContrastPair(name: "allergy flag", foreground: Palette.coralText, background: Palette.coralBg,
                         minimum: minimum),
            ContrastPair(name: "signed, sent", foreground: Palette.sageText, background: Palette.surface,
                         minimum: minimum),
            ContrastPair(name: "via your link", foreground: IconTile.Area.agenda.icon,
                         background: IconTile.Area.agenda.wash, minimum: minimum),
            ContrastPair(name: "chosen time", foreground: Palette.selectionInk, background: Palette.selectionFill,
                         minimum: minimum),
            ContrastPair(name: "sent bubble", foreground: Palette.ink, background: IconTile.Area.messages.wash,
                         minimum: minimum),
            ContrastPair(name: "Sent by you", foreground: Palette.sageText, background: IconTile.Area.messages.wash,
                         minimum: minimum),
            ContrastPair(name: "send button", foreground: IconTile.Area.messages.badge,
                         background: IconTile.Area.messages.icon, minimum: 3),
            ContrastPair(name: "ticked Latex", foreground: Palette.roseDeepText, background: Palette.selectionFill,
                         minimum: 3),
            ContrastPair(name: "slot edge", foreground: Palette.fieldBorder, background: Palette.surface, minimum: 3)
        ]
        for pair in pairs {
            let ratio = pair.ratio(in: appearance)
            #expect(ratio >= pair.minimum, "\(pair.name) in \(appearance.testDescription): \(ratio)")
        }
    }

    @Test("The camera's words read on its bars, and the tag on the lightest skin", arguments: Appearance.all)
    func wordsOnThePicture(appearance: Appearance) {
        let white = resolved(PhotoOverlayPalette.ink, in: appearance)
        let skin = resolved(WelcomeLoopPalette.lightestSkin, in: appearance)
        let places: [(String, UIColor)] = [
            ("Illustration", over(WelcomeLoopPalette.tagShade, skin, in: appearance)),
            ("Lined up", over(WelcomeLoopPalette.cameraLine, skin, in: appearance)),
            ("After pill", resolved(WelcomeLoopPalette.cameraPill, in: appearance)),
            ("top bar", over(WelcomeLoopPalette.cameraBar, skin, in: appearance))
        ]
        for (name, background) in places {
            let ratio = ContrastRatio.between(white, background)
            #expect(ratio >= 4.5, "\(name) in \(appearance.testDescription): \(ratio)")
        }
    }

    @Test("Each caption's icon reads on its tile", arguments: Appearance.all)
    func captionIcons(appearance: Appearance) {
        for beat in WelcomeLoopBeat.allCases {
            guard let area = beat.area else { continue }
            let pair = ContrastPair(name: "\(beat)", foreground: area.icon, background: area.wash, minimum: 3)
            #expect(pair.ratio(in: appearance) >= 3, "\(beat) in \(appearance.testDescription)")
        }
    }

    // MARK: - Helpers

    private func resolved(_ color: Color, in appearance: Appearance) -> UIColor {
        UIColor(color).resolvedColor(with: appearance.traits)
    }

    /// `top` (with its alpha) laid over the opaque `base`.
    private func over(_ top: Color, _ base: UIColor, in appearance: Appearance) -> UIColor {
        var upper = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        var lower = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        resolved(top, in: appearance).getRed(&upper.0, green: &upper.1, blue: &upper.2, alpha: &upper.3)
        base.getRed(&lower.0, green: &lower.1, blue: &lower.2, alpha: &lower.3)
        let alpha = upper.3
        return UIColor(
            red: upper.0 * alpha + lower.0 * (1 - alpha), green: upper.1 * alpha + lower.1 * (1 - alpha),
            blue: upper.2 * alpha + lower.2 * (1 - alpha), alpha: 1
        )
    }
}
