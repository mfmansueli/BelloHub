//
//  ColorVisionTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// Colors a person must tell apart stay apart for protanopia, deuteranopia and tritanopia as well
/// (accessibility-excellence.md section 2.2). About 1 in 12 men has a red-green deficiency, and the palette's statuses
/// are green, amber, orange, gray and red. The dots and the visit bars carry status by color; the words on the chips
/// and the washes behind the visit blocks do not need to (the words are read, the blocks get the status symbol with
/// Differentiate Without Color), so they are not held to this.
@Suite("Color vision")
struct ColorVisionTests {
    /// CIEDE2000 of 5 is a difference seen at a glance; under it two colors read as one at a distance.
    static let minimumDifference = 5.0

    /// Status pairs that the simulation cannot keep apart by color, kept on purpose because something else tells them
    /// apart: every status chip has its word, and Differentiate Without Color swaps the dot for the status symbol
    /// (`StatusPaletteTests`). Amber and red become one olive under full deuteranopia; a brighter amber would collide
    /// with the brand orange instead (measured 2026-11-26). A pair that recovers must leave this list.
    static let cueBackedPairs: Set<String> = ["pending/attention light deuteranopia"]

    @Test("Status dots stay apart in every kind of color vision, or are on the cue-backed list")
    @MainActor
    func statusDotsStayApart() {
        let found = Self.closePairs(StatusPalette.all.map { ($0.name, $0.style.dot) })

        #expect(found == Self.cueBackedPairs, "pairs under \(Self.minimumDifference): \(found.sorted())")
    }

    @Test("Tag colors stay apart in every kind of color vision")
    @MainActor
    func tagDotsStayApart() {
        let found = Self.closePairs(TagColor.allCases.map { ($0.rawValue, $0.dot) })

        #expect(found.isEmpty, "pairs under \(Self.minimumDifference): \(found.sorted())")
    }

    @Test("A selected chip stays apart from an unselected one through its ring in every kind of color vision")
    @MainActor
    func selectionRingStaysApart() {
        let found = Self.closePairs([("selectionInk", Palette.selectionInk), ("fieldBorder", Palette.fieldBorder)])

        #expect(found.isEmpty, "pairs under \(Self.minimumDifference): \(found.sorted())")
    }

    @Test("The simulation leaves gray alone and brings red and green much closer for protanopia")
    func simulationSanity() {
        let gray = UIColor(hex: 0x808080)
        #expect(ColorVision.protanopia.difference(gray, gray) < 0.001)
        let red = UIColor(hex: 0xCC0000)
        let green = UIColor(hex: 0x00CC00)
        // They stay apart in lightness (a protan sees red darker), so the hue difference is what collapses.
        #expect(ColorVision.protanopia.difference(red, green) < ColorVision.typical.difference(red, green) * 0.6)
    }

    /// Every pair of `colors` closer than the minimum, named "a/b appearance vision", in light and dark.
    @MainActor
    private static func closePairs(_ colors: [(String, Color)]) -> Set<String> {
        var found: Set<String> = []
        for appearance in [Appearance(isDark: false, isIncreasedContrast: false),
                           Appearance(isDark: true, isIncreasedContrast: false)] {
            let resolved = colors.map { ($0.0, UIColor($0.1).resolvedColor(with: appearance.traits)) }
            for (index, first) in resolved.enumerated() {
                for second in resolved[(index + 1)...] {
                    for vision in ColorVision.allCases
                    where vision.difference(first.1, second.1) < minimumDifference {
                        found.insert("\(first.0)/\(second.0) \(appearance.isDark ? "dark" : "light") \(vision)")
                    }
                }
            }
        }
        return found
    }
}
