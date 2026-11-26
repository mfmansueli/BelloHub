//
//  TallScript.swift
//  BelloHubUITests
//

import Foundation

/// Arabic and Devanagari text and the clipped-text audit. Until wave 5 every audit skipped any clipped report whose
/// label had one Arabic or Devanagari letter, so a real cut in `ar` or `hi` could never fail (s11-localization.md
/// section 5). The heuristic's mistake is narrower: it forecasts that text in these scripts "may be clipped at larger
/// Dynamic Type sizes" because it measures the fallback fonts (DM Sans has neither script) with Latin line metrics,
/// though SwiftUI draws the taller glyphs whole. Only that forecast is left; a report that the text is cut now is the
/// app's, whatever the script.
enum TallScript {
    /// Arabic, Arabic Supplement, Arabic Extended-A, Devanagari and Devanagari Extended.
    static let ranges: [ClosedRange<UInt32>] = [
        0x0600...0x06FF, 0x0750...0x077F, 0x08A0...0x08FF, 0x0900...0x097F, 0xA8E0...0xA8FF
    ]

    /// The text has at least one letter of these scripts.
    static func contains(_ text: String) -> Bool {
        text.unicodeScalars.contains { scalar in ranges.contains { $0.contains(scalar.value) } }
    }

    /// The report is the heuristic's forecast for larger sizes, not a cut it sees at the current one.
    static func isForecast(_ detail: String) -> Bool {
        let lowered = detail.lowercased()
        return lowered.contains("larger") || lowered.contains("may be")
    }
}
