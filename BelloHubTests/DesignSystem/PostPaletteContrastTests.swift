//
//  PostPaletteContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// Every pair of the published picture. Its colors do not follow the appearance, which the arguments prove, and the
/// words over a photo are measured on the worst photo there can be: white under the dark pill.
@MainActor
@Suite("PostPalette contrast")
struct PostPaletteContrastTests {
    @Test("Text on the paper is at least 4.5:1, light and dark", arguments: Appearance.all)
    func paper(appearance: Appearance) {
        for palette in [PostPalette.light, .dark] {
            for ink in [palette.ink, palette.ink2] {
                let pair = ContrastPair(name: "paper", foreground: ink, background: palette.paper, minimum: 4.5)
                #expect(pair.ratio(in: appearance) >= 4.5)
            }
        }
    }

    @Test("The word on a photo and the day under it are on their own solid label", arguments: Appearance.all)
    func label(appearance: Appearance) {
        let pair = ContrastPair(
            name: "label", foreground: PostPalette.labelInk, background: PostPalette.label, minimum: 4.5
        )
        #expect(pair.ratio(in: appearance) >= 4.5)
    }

    @Test("The page number and the swipe hint keep 4.5:1 over a white photo")
    func scrim() {
        let dark: CGFloat = 0x14 / 255
        let mixed = dark * PostPalette.scrimOpacity + (1 - PostPalette.scrimOpacity)
        let ratio = ContrastRatio.between(UIColor(PostPalette.scrimInk), UIColor(white: mixed, alpha: 1))
        #expect(ratio >= 4.5, "\(ratio):1")
    }

    @Test("The colors are the same in every appearance", arguments: Appearance.all)
    func fixed(appearance: Appearance) {
        let plain = Appearance.all[0]
        for color in [PostPalette.light.paper, PostPalette.dark.paper, PostPalette.label] {
            #expect(UIColor(color).resolvedColor(with: appearance.traits)
                == UIColor(color).resolvedColor(with: plain.traits))
        }
    }

    @Test("The tick box stands out from the page, ticked or not", arguments: Appearance.all)
    func tickBox(appearance: Appearance) {
        for color in [Palette.ink2, Palette.roseText] {
            let pair = ContrastPair(name: "tick", foreground: color, background: Palette.bg, minimum: 4.5)
            #expect(pair.ratio(in: appearance) >= 4.5)
        }
    }
}
