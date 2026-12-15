//
//  FormattersUnbrokenTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("Formatters.unbroken")
struct FormattersUnbrokenTests {
    /// The characters a line may break at: plain and thin spaces, and the dash with nothing holding it.
    private func breakPoints(_ text: String) -> [String] {
        let scalars = Array(text.unicodeScalars)
        return scalars.indices.compactMap { index in
            let scalar = scalars[index]
            if scalar == " " || scalar == "\u{2009}" { return String(scalar) }
            guard scalar == "\u{2013}" else { return nil }
            let before = index > 0 ? scalars[index - 1] : nil
            let after = index + 1 < scalars.count ? scalars[index + 1] : nil
            return before == "\u{2060}" && after == "\u{2060}" ? nil : "–"
        }
    }

    private func span(_ identifier: String) -> String {
        let formatters = Formatters(
            locale: Locale(identifier: identifier), timeZone: TimeZone(secondsFromGMT: 0) ?? .gmt, currencyCode: "USD"
        )
        let start = Date(timeIntervalSince1970: 9 * 3_600 + 1_800)
        return formatters.timeSpan(from: start, to: start.addingTimeInterval(3_600))
    }

    @Test("A visit's range has no place to break, in a language with thin spaces around the dash and in one without",
          arguments: ["en_US", "pt_BR", "fr_FR", "de_DE", "es_MX", "ar"])
    func rangeStaysWhole(identifier: String) {
        let range = Formatters.unbroken(span(identifier))
        let scalars = range.unicodeScalars.map { String($0.value, radix: 16) }
        #expect(breakPoints(range).isEmpty, "\(identifier): \(scalars)")
    }

    @Test("Read aloud, the joiners are gone and the times are as before")
    func spokenAsBefore() {
        let range = span("en_US")
        let spoken = SpokenLabel.clean(Formatters.unbroken(range))
        #expect(!spoken.unicodeScalars.contains("\u{2060}"))
        #expect(spoken == SpokenLabel.clean(range))
    }

    @Test("Words around the ranges keep their own spaces")
    func wordsStillWrap() {
        #expect(Formatters.unbroken("free 9:00–11:00 and 12:00–18:00").contains(" and "))
    }
}
