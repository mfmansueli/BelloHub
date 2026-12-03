//
//  MistContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// Words on the mist (D161) are measured where all four clouds meet at their peaks, in every pair of colors a client
/// can have and at every mix on the way there, so no place on the mist is worse (CLAUDE.md section 5).
@MainActor
@Suite("Mist contrast")
struct MistContrastTests {
    private typealias RGB = [CGFloat]

    private func rgb(_ color: Color, in appearance: Appearance) -> RGB {
        var (red, green, blue, alpha) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        UIColor(color).resolvedColor(with: appearance.traits).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return [red, green, blue]
    }

    /// Every mix of the four clouds, each from nothing to its peak in four steps.
    private func mixes(
        _ pair: AvatarPalette, _ strength: MistPalette.Strength, in appearance: Appearance
    ) -> [UIColor] {
        let isIncreased = appearance.isIncreasedContrast
        let peak = MistPalette.peak(strength, isIncreasedContrast: isIncreased)
        let tealPeak = MistPalette.tealPeak(strength, isIncreasedContrast: isIncreased)
        let layers = [(MistPalette.orange, peak), (pair.start, peak), (pair.end, peak), (MistPalette.teal, tealPeak)]
        var colors = [rgb(Palette.bg, in: appearance)]
        for (color, opacity) in layers {
            let top = rgb(color, in: appearance)
            colors = colors.flatMap { base in
                (0...4).map { step in
                    let alpha = CGFloat(opacity) * CGFloat(step) / 4
                    return zip(top, base).map { $0 * alpha + $1 * (1 - alpha) }
                }
            }
        }
        return colors.map { UIColor(red: $0[0], green: $0[1], blue: $0[2], alpha: 1) }
    }

    private func worst(
        _ text: Color, _ strength: MistPalette.Strength, _ pair: AvatarPalette, in appearance: Appearance
    ) -> Double {
        let color = UIColor(text).resolvedColor(with: appearance.traits)
        return mixes(pair, strength, in: appearance).map { ContrastRatio.between(color, $0) }.min() ?? 0
    }

    @Test("ink and coralText read on the full mist, ink2 as well on the quiet one", arguments: Appearance.all)
    func words(appearance: Appearance) {
        let minimum = appearance.isIncreasedContrast ? 7.0 : 4.5
        for pair in AvatarPalette.allCases {
            for strength in MistPalette.Strength.allCases {
                var tokens: [(String, Color)] = [("ink", Palette.ink), ("coralText", Palette.coralText)]
                if strength == .quiet { tokens.append(("ink2", Palette.ink2)) }
                for (name, token) in tokens {
                    let ratio = worst(token, strength, pair, in: appearance)
                    let place = "\(name) on \(strength) \(pair) in \(appearance.testDescription)"
                    #expect(ratio >= minimum, "\(place): \(ratio)")
                }
            }
        }
    }

    @Test("A round action's icon reads on its circle", arguments: Appearance.all)
    func roundActions(appearance: Appearance) {
        let pairs = [
            ContrastPair(name: "ink on roundFill", foreground: Palette.ink, background: Palette.roundFill,
                         minimum: 4.5),
            ContrastPair(name: "onAction on action", foreground: Palette.onAction, background: Palette.action,
                         minimum: 4.5)
        ]
        for pair in pairs {
            #expect(pair.ratio(in: appearance) >= pair.minimum, "\(pair.name) in \(appearance.testDescription)")
        }
    }
}
