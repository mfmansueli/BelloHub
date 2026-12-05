//
//  AreaPaletteContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// The icon colors of the areas (D158), in light, dark and with Increase Contrast.
@MainActor
@Suite("Area palette contrast")
struct AreaPaletteContrastTests {
    /// A difference of 5 is seen at a glance (as in `ColorVisionTests`); on white the gray wash has always been the
    /// quietest one (4.1).
    private static let darkWashDifference = 5.0
    private static let lightWashDifference = 4.0

    private static let icons: [ContrastPair] = IconTile.Area.allCases.flatMap { area in
        [
            ContrastPair(name: "\(area.rawValue) icon on its wash", foreground: area.icon, background: area.wash,
                         minimum: 3),
            ContrastPair(name: "\(area.rawValue) icon on its badge", foreground: area.icon, background: area.badge,
                         minimum: 3)
        ]
    } + [
        ContrastPair(name: "a row that deletes: coralText on coralBg", foreground: Palette.coralText,
                     background: Palette.coralBg, minimum: 3),
        ContrastPair(name: "a chosen card: roseDeepText on roseWash", foreground: Palette.roseDeepText,
                     background: Palette.roseWash, minimum: 3),
        ContrastPair(name: "a card not chosen: neutralText on neutralWash", foreground: Palette.neutralText,
                     background: Palette.neutralWash, minimum: 3)
    ]

    /// The words of an insight tile sit on the area's wash.
    private static let words: [ContrastPair] = IconTile.Area.allCases.map { area in
        ContrastPair(name: "onBrandCard on the \(area.rawValue) wash", foreground: Palette.onBrandCard,
                     background: area.wash, minimum: 4.5)
    }

    @Test("Every icon reaches 3:1 on its wash and its badge, 4.5:1 with Increase Contrast", arguments: Appearance.all)
    func iconsAreSeen(appearance: Appearance) {
        for pair in Self.icons {
            let ratio = pair.ratio(in: appearance)
            let minimum = appearance.isIncreasedContrast ? 4.5 : pair.minimum
            #expect(ratio >= minimum, "\(pair.name) is \(ratio):1 in \(appearance.testDescription)")
        }
    }

    @Test("The words on a tile reach 4.5:1, 7:1 with Increase Contrast", arguments: Appearance.all)
    func wordsAreRead(appearance: Appearance) {
        for pair in Self.words {
            let ratio = pair.ratio(in: appearance)
            let minimum = appearance.isIncreasedContrast ? 7 : pair.minimum
            #expect(ratio >= minimum, "\(pair.name) is \(ratio):1 in \(appearance.testDescription)")
        }
    }

    @Test("Increase Contrast makes every area icon stronger", arguments: [false, true])
    func increasedContrastIsStronger(isDark: Bool) {
        let normal = Appearance(isDark: isDark, isIncreasedContrast: false)
        let increased = Appearance(isDark: isDark, isIncreasedContrast: true)
        for area in IconTile.Area.allCases {
            let pair = ContrastPair(name: area.rawValue, foreground: area.icon, background: area.wash, minimum: 3)
            #expect(pair.ratio(in: increased) > pair.ratio(in: normal), "\(area.rawValue), dark: \(isDark)")
        }
    }

    @Test("Every wash is seen on the card it sits on", arguments: Appearance.all)
    func washesShowOnTheCard(appearance: Appearance) {
        let card = UIColor(Palette.surface).resolvedColor(with: appearance.traits)
        let minimum = appearance.isDark ? Self.darkWashDifference : Self.lightWashDifference
        for area in IconTile.Area.allCases {
            let wash = UIColor(area.wash).resolvedColor(with: appearance.traits)
            let difference = ColorVision.typical.difference(wash, card)
            #expect(difference >= minimum, "\(area.rawValue) is \(difference) in \(appearance.testDescription)")
        }
    }

    /// For typical color vision only: blue and violet read as one to a red-green deficiency, so the symbol and the
    /// words always say the subject and the color never stands alone (D158).
    @Test("No two areas share a color, and none is the orange of what she can tap", arguments: Appearance.all)
    func areasAreApart(appearance: Appearance) {
        let resolved = (IconTile.Area.allCases.map { ($0.rawValue, $0.icon) } + [("accent", Palette.accent)])
            .map { ($0.0, UIColor($0.1).resolvedColor(with: appearance.traits)) }
        for (index, first) in resolved.enumerated() {
            for second in resolved[(index + 1)...] {
                let difference = ColorVision.typical.difference(first.1, second.1)
                #expect(difference >= 10, "\(first.0)/\(second.0): \(difference)")
            }
        }
    }
}
