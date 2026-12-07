//
//  MistContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// Words on the mist (D164) are measured on the worst frame of every cloud's round, with the clouds on top of each
/// other where their paths cross, in every pair of colors a client can have (CLAUDE.md section 5).
@MainActor
@Suite("Mist contrast")
struct MistContrastTests {
    private typealias RGB = [Double]

    private let size = CGSize(width: 402, height: 874)

    private static let pairs: [AvatarPalette?] = [nil] + AvatarPalette.allCases

    private func rgb(_ color: Color, in appearance: Appearance) -> RGB {
        var (red, green, blue, alpha) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        UIColor(color).resolvedColor(with: appearance.traits).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return [Double(red), Double(green), Double(blue)]
    }

    /// The places where the clouds meet, over 21,840 s: the time after which all four rounds start together again. The
    /// step shares no factor with any round, so every part of every path is seen.
    private func meetings() -> [[Double]] {
        let radius = MistDrift.diameter(in: size) / 2
        var found: [[Double]] = []
        for second in stride(from: 0.0, to: 21_840, by: 37) {
            let centers = MistDrift.clouds.indices.map { MistDrift.center($0, elapsed: second, in: size) }
            for across in stride(from: CGFloat(6), to: size.width, by: 26) {
                for down in stride(from: CGFloat(6), to: size.height, by: 26) {
                    let cover = centers.map {
                        MistPalette.coverage(at: hypot($0.x - across, $0.y - down), radius: radius)
                    }
                    // Fainter places are never the worst.
                    if cover.reduce(0, +) > 0.8 { found.append(cover) }
                }
            }
        }
        return found
    }

    /// The color of the worst place for text: the lightest in dark, the darkest in light.
    private func worst(_ meetings: [[Double]], pair: AvatarPalette?, in appearance: Appearance) -> UIColor {
        let base = rgb(Palette.bg, in: appearance)
        let colors = MistPalette.colors(for: pair).map { rgb($0, in: appearance) }
        let opacities = MistPalette.opacities(
            isDark: appearance.isDark, isIncreasedContrast: appearance.isIncreasedContrast
        )
        var worst = base
        var level = brightness(base)
        for cover in meetings {
            var mixed = base
            for index in colors.indices {
                let alpha = cover[index] * opacities[index]
                for part in 0..<3 { mixed[part] = colors[index][part] * alpha + mixed[part] * (1 - alpha) }
            }
            let new = brightness(mixed)
            if appearance.isDark ? new > level : new < level { (worst, level) = (mixed, new) }
        }
        return UIColor(red: worst[0], green: worst[1], blue: worst[2], alpha: 1)
    }

    private func brightness(_ color: RGB) -> Double {
        let linear = color.map { $0 <= 0.04045 ? $0 / 12.92 : pow(($0 + 0.055) / 1.055, 2.4) }
        return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]
    }

    @Test("Every text token used on the mist reads on its worst frame", arguments: Appearance.all)
    func words(appearance: Appearance) {
        let minimum = appearance.isIncreasedContrast ? 7.0 : 4.5
        let tokens: [(String, Color)] = [
            ("ink", Palette.ink), ("ink2", Palette.ink2), ("coralText", Palette.coralText),
            ("roseDeepText", Palette.roseDeepText), ("amberDeepText", Palette.amberDeepText),
            ("sageText", Palette.sageText)
        ] + IconTile.Area.allCases.map { ("\($0.rawValue) date", $0.icon) }
        let meetings = meetings()
        for pair in Self.pairs {
            let background = worst(meetings, pair: pair, in: appearance)
            for (name, token) in tokens {
                let ratio = ContrastRatio.between(
                    UIColor(token).resolvedColor(with: appearance.traits), background
                )
                let place = "\(name) on \(pair.map { "\($0)" } ?? "brand") in \(appearance.testDescription)"
                // The area colors are the dates of the accessibility sizes: large text.
                let needed = name.hasSuffix("date") ? 4.5 : minimum
                #expect(ratio >= needed, "\(place): \(ratio)")
            }
        }
    }

    /// The welcome (D194): its loop's caption and its headline are ink on the brand's mist, over the whole screen.
    @Test("The welcome's caption and headline read on the brand mist's worst point", arguments: Appearance.all)
    func welcomeWords(appearance: Appearance) {
        let background = worst(meetings(), pair: nil, in: appearance)
        let ratio = ContrastRatio.between(UIColor(Palette.ink).resolvedColor(with: appearance.traits), background)
        #expect(ratio >= (appearance.isIncreasedContrast ? 7 : 4.5), "\(appearance.testDescription): \(ratio)")
    }

    @Test("The steps done and the edge of a field stay visible", arguments: Appearance.all)
    func shapes(appearance: Appearance) {
        let background = worst(meetings(), pair: nil, in: appearance)
        for (name, color) in [("steps done", Palette.accent), ("field edge", Palette.fieldBorder)] {
            let ratio = ContrastRatio.between(UIColor(color).resolvedColor(with: appearance.traits), background)
            #expect(ratio >= 3, "\(name) in \(appearance.testDescription): \(ratio)")
        }
    }

    @Test("Every dot of a line reads on its worst frame", arguments: Appearance.all)
    func dots(appearance: Appearance) {
        let dots: [TimelineDot] = [
            .alert, .quiet, .hollow, .open, .needed, .repeated, .changed, .add, .area(.clients), .area(.agenda),
            .area(.forms)
        ]
        let meetings = meetings()
        for pair in Self.pairs {
            let background = worst(meetings, pair: pair, in: appearance)
            for dot in dots {
                let ratio = ContrastRatio.between(
                    UIColor(dot.color).resolvedColor(with: appearance.traits), background
                )
                #expect(ratio >= 3, "\(dot) on \(pair.map { "\($0)" } ?? "brand"): \(ratio)")
            }
        }
    }

    @Test("The words of a message read on its bubble, and the ranges on their band", arguments: Appearance.all)
    func bubbles(appearance: Appearance) {
        let bubble = IconTile.Area.messages.wash
        var pairs = [
            ContrastPair(name: "ink on the bubble", foreground: Palette.ink, background: bubble, minimum: 4.5),
            ContrastPair(name: "link on the bubble", foreground: Palette.roseDeepText, background: bubble,
                         minimum: 4.5)
        ]
        pairs += [IconTile.Area.clients, .forms].map {
            ContrastPair(name: "ink on \($0.rawValue)", foreground: Palette.ink, background: $0.wash, minimum: 4.5)
        }
        for pair in pairs {
            #expect(pair.ratio(in: appearance) >= pair.minimum, "\(pair.name) in \(appearance.testDescription)")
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
