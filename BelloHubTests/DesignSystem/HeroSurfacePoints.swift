//
//  HeroSurfacePoints.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import UIKit

/// The points of the hero surface where words and parts are measured, in one appearance (CLAUDE.md section 5: the worst
/// point, not the average). Each glow, and each glow with the mist on top, at its peak over both ends of the gradient,
/// plus the two ends bare. The math follows `HeroSurface`: the gradient, then the orange glow, the second glow and the
/// mist, each laid over what is under it.
enum HeroSurfacePoints {
    struct Point {
        let name: String
        let color: UIColor
    }

    @MainActor
    static func all(in appearance: Appearance) -> [Point] {
        let opacities = HeroPalette.opacities(for: appearance.isDark ? .dark : .light)
        let rose = resolved(HeroPalette.glowRose, in: appearance)
        let second = resolved(HeroPalette.glowSage, in: appearance)
        let ends = [
            ("gradient start", resolved(HeroPalette.gradientStart, in: appearance)),
            ("gradient end", resolved(HeroPalette.gradientEnd, in: appearance))
        ]
        return ends.flatMap { name, end in
            [
                Point(name: name, color: end),
                Point(name: "orange glow peak on the \(name)", color: lay(rose, opacities.glowRose, over: end)),
                Point(
                    name: "orange glow and mist on the \(name)", color: lay(rose, opacities.worstGlow, over: end)
                ),
                Point(name: "second glow peak on the \(name)", color: lay(second, opacities.glowSage, over: end)),
                Point(
                    name: "second glow and mist on the \(name)",
                    color: lay(rose, opacities.mist, over: lay(second, opacities.glowSage, over: end))
                )
            ]
        }
    }

    @MainActor
    static func resolved(_ color: Color, in appearance: Appearance) -> UIColor {
        UIColor(color).resolvedColor(with: appearance.traits)
    }

    private static func lay(_ top: UIColor, _ opacity: Double, over bottom: UIColor) -> UIColor {
        var (topRed, topGreen, topBlue, topAlpha) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        var (red, green, blue, alpha) = (CGFloat(0), CGFloat(0), CGFloat(0), CGFloat(0))
        top.getRed(&topRed, green: &topGreen, blue: &topBlue, alpha: &topAlpha)
        bottom.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        let share = CGFloat(opacity)
        func mix(_ over: CGFloat, _ under: CGFloat) -> CGFloat { over * share + under * (1 - share) }
        return UIColor(
            red: mix(topRed, red), green: mix(topGreen, green), blue: mix(topBlue, blue), alpha: 1
        )
    }
}
