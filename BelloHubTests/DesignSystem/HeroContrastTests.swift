//
//  HeroContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// Words and parts on the hero, measured at every worst point of its surface (`HeroSurfacePoints`: the glows and the
/// mist at their peaks over both ends of the gradient), in light ("Anoitecer", blue to purple, D192) and in dark
/// (graphite), each with and without Increase Contrast.
@MainActor
@Suite("Hero contrast")
struct HeroContrastTests {
    private struct Token {
        let name: String
        let color: Color
        /// 4.5 for text, 3 for an edge.
        let minimum: Double
    }

    private static let onTheSurface: [Token] = [
        Token(name: "ink", color: HeroPalette.ink, minimum: 4.5),
        Token(name: "ink2", color: HeroPalette.ink2, minimum: 4.5),
        // An allergy on Home's card (D162).
        Token(name: "alert", color: HeroPalette.alert, minimum: 4.5),
        // "Last time" and its bar on Home's card (D162).
        Token(name: "clients", color: HeroPalette.clients, minimum: 4.5),
        // "See what's missing" on the booking link card (FD-55).
        Token(name: "accent", color: HeroPalette.accent, minimum: 4.5),
        // The edge of a chip or a row.
        Token(name: "raisedEdge", color: HeroPalette.raisedEdge, minimum: 3)
    ]

    private static let onTheRaisedBlock: [Token] = [
        Token(name: "ink", color: HeroPalette.ink, minimum: 4.5),
        Token(name: "ink2", color: HeroPalette.ink2, minimum: 4.5),
        Token(name: "alert", color: HeroPalette.alert, minimum: 4.5),
        Token(name: "raisedEdge", color: HeroPalette.raisedEdge, minimum: 3)
    ]

    private func ratio(_ token: Token, on background: UIColor, in appearance: Appearance) -> Double {
        ContrastRatio.between(HeroSurfacePoints.resolved(token.color, in: appearance), background)
    }

    @Test("Words reach 4.5:1 and edges 3:1 at every point of the hero", arguments: Appearance.all)
    func everyPointOfTheSurface(appearance: Appearance) {
        for point in HeroSurfacePoints.all(in: appearance) {
            for token in Self.onTheSurface {
                let value = ratio(token, on: point.color, in: appearance)
                #expect(
                    value >= token.minimum,
                    "hero \(token.name) on \(point.name) is \(value):1 in \(appearance.testDescription)"
                )
            }
        }
    }

    @Test("Quiet chips and buttons keep their words and their edge", arguments: Appearance.all)
    func theRaisedBlock(appearance: Appearance) {
        let raised = HeroSurfacePoints.resolved(HeroPalette.raised, in: appearance)
        for token in Self.onTheRaisedBlock {
            let value = ratio(token, on: raised, in: appearance)
            #expect(
                value >= token.minimum, "hero \(token.name) on raised is \(value):1 in \(appearance.testDescription)"
            )
        }
    }

    @Test("Increase Contrast never lowers a hero ratio", arguments: [false, true])
    func increasedContrastIsNeverWorse(isDark: Bool) {
        let normal = Appearance(isDark: isDark, isIncreasedContrast: false)
        let increased = Appearance(isDark: isDark, isIncreasedContrast: true)
        let normalPoints = HeroSurfacePoints.all(in: normal)
        let increasedPoints = HeroSurfacePoints.all(in: increased)
        for (before, after) in zip(normalPoints, increasedPoints) {
            for token in Self.onTheSurface {
                #expect(
                    ratio(token, on: after.color, in: increased) >= ratio(token, on: before.color, in: normal) - 0.001,
                    "hero \(token.name) on \(before.name) got worse with Increase Contrast"
                )
            }
        }
    }

    @Test("Dark keeps the graphite hero exactly as it was (D192 changes light only)")
    func darkIsUnchanged() {
        let dark = Appearance(isDark: true, isIncreasedContrast: false)
        let expected: [(Color, UInt32)] = [
            (HeroPalette.gradientStart, 0x262626), (HeroPalette.gradientEnd, 0x141414),
            (HeroPalette.glowRose, 0xFF5A1F), (HeroPalette.glowSage, 0xFFB48A), (HeroPalette.ink, 0xFFFFFF),
            (HeroPalette.ink2, 0xD6D6D3), (HeroPalette.alert, 0xFFD9D2), (HeroPalette.clients, 0xD2BBFF),
            (HeroPalette.raised, 0x3A3A3A), (HeroPalette.raisedEdge, 0xA6A6A3)
        ]
        for (color, hex) in expected {
            // Components, not `==`: two UIColor objects with the same color can still differ as objects.
            let actual = HeroSurfacePoints.resolved(color, in: dark).cgColor.components ?? []
            let wanted = UIColor(hex: hex).cgColor.components ?? []
            #expect(actual.count == wanted.count, "\(String(hex, radix: 16)) has another color space")
            for (got, want) in zip(actual, wanted) {
                #expect(abs(got - want) < 0.002, "dark hero color \(String(hex, radix: 16)) changed")
            }
        }
        #expect(HeroPalette.opacities(for: .dark) == HeroPalette.Opacities(glowRose: 0.34, glowSage: 0.10, mist: 0.16))
    }
}
