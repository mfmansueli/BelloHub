//
//  APCAContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

@Suite("APCA contrast")
struct APCAContrastTests {
    private static func color(_ hex: UInt32) -> UIColor { UIColor(hex: hex) }

    @Test("The function matches the APCA-W3 reference values",
          arguments: [(0x888888, 0xFFFFFF, 63.056), (0xFFFFFF, 0x888888, -68.541), (0x000000, 0xAAAAAA, 58.146),
                      (0xAAAAAA, 0x000000, -56.241), (0x112233, 0xDDEEFF, 91.668), (0xDDEEFF, 0x112233, -93.068)])
    func referenceVectors(text: UInt32, background: UInt32, expected: Double) {
        let value = APCAContrast.lightness(text: Self.color(text), background: Self.color(background))

        #expect(abs(value - expected) < 0.01, "Lc \(value), expected \(expected)")
    }

    @Test("Identical colors have no contrast")
    func identical() {
        #expect(APCAContrast.lightness(text: Self.color(0x777777), background: Self.color(0x777777)) == 0)
    }

    /// The report (never a failure until WCAG 3 settles): every palette text and part pair in the four appearances,
    /// with the bronze level it is held to and whether it reaches it. Printed to the test log and attached to the
    /// result, so a design review reads the outliers.
    @Test("APCA report of every palette pair (report only)", arguments: Appearance.all)
    @MainActor
    func report(appearance: Appearance) {
        var lines = ["APCA Lc, \(appearance.testDescription): pair, Lc, level, reaches"]
        let pairs = PaletteContrastTests.textPairs.map { ($0, APCAContrast.Level.text) }
            + PaletteContrastTests.partPairs.map { ($0, APCAContrast.Level.large) }
        var below = 0
        for (pair, level) in pairs {
            let value = APCAContrast.lightness(
                text: UIColor(pair.foreground).resolvedColor(with: appearance.traits),
                background: UIColor(pair.background).resolvedColor(with: appearance.traits)
            )
            let reaches = abs(value) >= level.rawValue
            if !reaches { below += 1 }
            let lc = String(format: "%.1f", value)
            lines.append("\(pair.name), \(lc), \(Int(level.rawValue)), \(reaches ? "yes" : "BELOW")")
        }
        lines.append("\(below) of \(pairs.count) pairs below their bronze level")
        let text = lines.joined(separator: "\n")
        print(text)
        let name = "apca-\(appearance.isDark ? "dark" : "light")\(appearance.isIncreasedContrast ? "-increased" : "")"
        Attachment.record(text, named: "\(name).csv")
        #expect(pairs.count == PaletteContrastTests.textPairs.count + PaletteContrastTests.partPairs.count)
    }
}
