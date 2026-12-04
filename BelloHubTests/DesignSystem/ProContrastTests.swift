//
//  ProContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// The words on the Pro effects (D178), measured on their worst point (CLAUDE.md section 5): on the aurora where its
/// three clouds overlap at their peak, over the page and over the mist's strongest cloud; on the member card where its
/// holographic sheen is brightest. The chosen plan's turning border keeps 3:1 on the row in every color it shows.
@Suite("Pro contrast")
struct ProContrastTests {
    private struct RGB {
        let red: CGFloat
        let green: CGFloat
        let blue: CGFloat

        @MainActor
        init(_ color: Color, in appearance: Appearance) {
            var red: CGFloat = 0
            var green: CGFloat = 0
            var blue: CGFloat = 0
            var alpha: CGFloat = 0
            UIColor(color).resolvedColor(with: appearance.traits)
                .getRed(&red, green: &green, blue: &blue, alpha: &alpha)
            self.red = red
            self.green = green
            self.blue = blue
        }

        init(red: CGFloat, green: CGFloat, blue: CGFloat) {
            self.red = red
            self.green = green
            self.blue = blue
        }

        /// `top` at `opacity` over this color.
        func under(_ top: RGB, opacity: Double) -> RGB {
            let mix = { (over: CGFloat, under: CGFloat) in over * opacity + under * (1 - opacity) }
            return RGB(red: mix(top.red, red), green: mix(top.green, green), blue: mix(top.blue, blue))
        }

        var color: UIColor { UIColor(red: red, green: green, blue: blue, alpha: 1) }
    }

    /// The aurora's three clouds at their peak, over `base`, in the order they are drawn.
    @MainActor
    private static func aurora(over base: RGB, in appearance: Appearance) -> RGB {
        let opacities = ProPalette.auroraOpacities(
            isDark: appearance.isDark, isIncreasedContrast: appearance.isIncreasedContrast
        )
        return zip(ProPalette.auroraColors, opacities).reduce(base) { color, cloud in
            color.under(RGB(cloud.0, in: appearance), opacity: cloud.1)
        }
    }

    /// The aurora's worst points: over the plain page, and over the mist's orange cloud at its peak.
    @MainActor
    private static func auroraPoints(in appearance: Appearance) -> [(name: String, color: UIColor)] {
        let page = RGB(Palette.bg, in: appearance)
        let mistOpacity = MistPalette.opacities(
            isDark: appearance.isDark, isIncreasedContrast: appearance.isIncreasedContrast
        )[0]
        let mist = page.under(RGB(MistPalette.orange, in: appearance), opacity: mistOpacity)
        return [
            ("aurora over the page", aurora(over: page, in: appearance).color),
            ("aurora over the mist", aurora(over: mist, in: appearance).color)
        ]
    }

    private static let auroraTexts: [(name: String, color: Color)] = [
        ("wordmark and the door's line (ink)", Palette.ink),
        ("PRO (metal)", ProPalette.metal),
        ("PRO under its light (metal shine)", ProPalette.metalShine)
    ]

    @Test("Words on the aurora reach 4.5:1 at its brightest point, 7:1 with Increase Contrast",
          arguments: Appearance.all)
    @MainActor
    func auroraTexts(appearance: Appearance) {
        let minimum = appearance.isIncreasedContrast ? 7.0 : 4.5
        for point in Self.auroraPoints(in: appearance) {
            for text in Self.auroraTexts {
                let ratio = ContrastRatio.between(
                    UIColor(text.color).resolvedColor(with: appearance.traits), point.color
                )
                #expect(
                    ratio >= minimum, "\(text.name) on \(point.name) is \(ratio):1 in \(appearance.testDescription)"
                )
            }
        }
    }

    @Test("The chosen plan's border keeps 3:1 on the row in each of its colors", arguments: Appearance.all)
    @MainActor
    func borderColors(appearance: Appearance) {
        for (index, color) in ProPalette.borderColors.enumerated() {
            let ratio = ContrastPair(
                name: "border \(index)", foreground: color, background: Palette.surface, minimum: 3
            ).ratio(in: appearance)
            #expect(ratio >= 3, "border color \(index) is \(ratio):1 in \(appearance.testDescription)")
        }
    }

    @Test("The member card's words read where its sheen is brightest")
    @MainActor
    func memberCard() {
        let appearance = Appearance(isDark: true, isIncreasedContrast: false)
        let card = RGB(ProPalette.cardStart, in: appearance)
        let points = ProPalette.holoColors.enumerated().map { index, color in
            card.under(RGB(color, in: appearance), opacity: ProPalette.holoOpacity * [1, 0.82, 0.64][index])
        }
        let texts: [(name: String, color: Color)] = [
            ("name", ProPalette.cardInk), ("member since", ProPalette.cardInk2), ("PRO", ProPalette.cardAccent)
        ]
        for point in points + [card, RGB(ProPalette.cardEnd, in: appearance)] {
            for text in texts {
                let ratio = ContrastRatio.between(UIColor(text.color), point.color)
                #expect(ratio >= 4.5, "\(text.name) on the card is \(ratio):1")
            }
        }
        #expect(ContrastRatio.between(UIColor(ProPalette.cardInk), UIColor(ProPalette.cardPill)) >= 4.5)
    }
}
