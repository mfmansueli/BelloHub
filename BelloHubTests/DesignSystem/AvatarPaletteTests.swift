//
//  AvatarPaletteTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

@Suite("AvatarPalette and Initials")
struct AvatarPaletteTests {
    @Test("A person keeps the same pair for the same id")
    func pairIsStable() {
        let first = AvatarPalette.pair(for: "client-42")

        for _ in 0..<5 {
            #expect(AvatarPalette.pair(for: "client-42") == first)
        }
    }

    @Test("Known ids map to known pairs (FNV-1a is the contract, so a refactor cannot reshuffle colors)")
    func knownVectors() {
        #expect(AvatarPalette.pair(for: "") == AvatarPalette.allCases[Int(UInt64(0xcbf2_9ce4_8422_2325) % 8)])
        #expect(AvatarPalette.pair(for: "a") == AvatarPalette.allCases[Int(UInt64(0xaf63_dc4c_8601_ec8c) % 8)])
    }

    @Test("Ids spread over all eight pairs")
    func idsSpreadOverAllPairs() {
        #expect(AvatarPalette.allCases.count == 8)
        let used = Set((0..<200).map { AvatarPalette.pair(for: "id-\($0)") })

        #expect(used.count == AvatarPalette.allCases.count)
    }

    /// The shade is part of the circle the initials sit on, so each end is measured plain and under the shade.
    @Test("Initials reach 4.5:1 on both ends of every gradient and under its shade, 7:1 with Increase Contrast",
          arguments: Appearance.all)
    @MainActor
    func initialsAreReadable(appearance: Appearance) {
        let minimum = appearance.isIncreasedContrast ? 7.0 : 4.5
        for pair in AvatarPalette.allCases {
            let text = UIColor(pair.text).resolvedColor(with: appearance.traits)
            for end in [pair.start, pair.end] {
                let plain = UIColor(end).resolvedColor(with: appearance.traits)
                let shade = UIColor(AvatarPalette.shade).resolvedColor(with: appearance.traits)
                for background in [plain, flatten(shade, over: plain)] {
                    let ratio = ContrastRatio.between(text, background)
                    #expect(ratio >= minimum, "\(pair) initials are \(ratio):1 in \(appearance.testDescription)")
                }
            }
        }
    }

    @Test("Every pair is seen on a row's card, and no two pairs are the same", arguments: Appearance.all)
    @MainActor
    func pairsAreSeen(appearance: Appearance) {
        let card = UIColor(Palette.surface).resolvedColor(with: appearance.traits)
        var seen = Set<[UIColor]>()
        for pair in AvatarPalette.allCases {
            let ends = [pair.start, pair.end].map { UIColor($0).resolvedColor(with: appearance.traits) }
            for end in ends {
                let difference = ColorVision.typical.difference(end, card)
                #expect(difference >= 5, "\(pair) is \(difference) from the card in \(appearance.testDescription)")
            }
            #expect(seen.insert(ends).inserted, "\(pair) repeats another pair")
        }
    }

    private func flatten(_ top: UIColor, over base: UIColor) -> UIColor {
        var (red, green, blue, alpha) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        var (baseRed, baseGreen, baseBlue, baseAlpha) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        top.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        base.getRed(&baseRed, green: &baseGreen, blue: &baseBlue, alpha: &baseAlpha)
        return UIColor(
            red: red * alpha + baseRed * (1 - alpha), green: green * alpha + baseGreen * (1 - alpha),
            blue: blue * alpha + baseBlue * (1 - alpha), alpha: 1
        )
    }

    @Test("Initials are the first letters of the first and last words",
          arguments: [
              ("Camila Rocha", "CR"),
              ("Maria de Fátima Souza", "MS"),
              ("ana", "A"),
              ("  Julia   Mendes ", "JM"),
              ("", "")
          ])
    func initials(name: String, expected: String) {
        #expect(Initials.make(from: name, locale: Locale(identifier: "en_US")) == expected)
    }

    @Test("Bidi isolates and direction marks around a name never take a letter's place")
    func initialsSkipInvisibleMarks() {
        let english = Locale(identifier: "en_US")
        #expect(Initials.make(from: "\u{2068}Mariana Souza\u{2069}", locale: english) == "MS")
        #expect(Initials.make(from: "\u{200E}Costa, Carla", locale: english) == "CC")
        #expect(Initials.make(from: "\u{2068}\u{2069}", locale: english).isEmpty)
    }

    @Test("Turkish casing is applied to initials")
    func turkishInitials() {
        #expect(Initials.make(from: "ilker yıldız", locale: Locale(identifier: "tr_TR")) == "İY")
    }

    @Test("Scripts without case keep their letters")
    func scriptsWithoutCase() {
        #expect(Initials.make(from: "سارة أحمد", locale: Locale(identifier: "ar_SA")) == "سأ")
        // The first user-perceived character of "प्रिया" is the conjunct plus vowel sign "प्रि", not a lone "प".
        #expect(Initials.make(from: "प्रिया शर्मा", locale: Locale(identifier: "hi_IN")) == "प्रिश")
    }
}
