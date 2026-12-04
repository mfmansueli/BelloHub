//
//  SpokenLabelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("SpokenLabel")
struct SpokenLabelTests {
    private static let localizations = AppLocalization.allCases.map(\.rawValue)

    @Test("Parts are joined in order, with no middle dot and no isolate mark, in every localization",
          arguments: localizations)
    func joinsCleanly(id: String) {
        let locale = Locale(identifier: id)
        let label = SpokenLabel.join(
            [BidiIsolate.wrap("Maria Silva"), BidiIsolate.wrapLeftToRight("10:00"), "Confirmed"], locale: locale
        )

        #expect(!label.contains("·"))
        #expect(!label.unicodeScalars.contains { (0x2066...0x2069).contains($0.value) }, "\(id): \(label)")
        guard let maria = label.range(of: "Maria Silva"), let time = label.range(of: "10:00"),
              let word = label.range(of: "Confirmed") else {
            Issue.record("\(id): a part is missing from \"\(label)\"")
            return
        }
        #expect(maria.upperBound <= time.lowerBound && time.upperBound <= word.lowerBound, "\(id): \(label)")
    }

    @Test("The separator is the short middle one of the locale's list, never \"and\" before the last item",
          arguments: localizations)
    func separatorIsNotAConjunction(id: String) {
        let separator = SpokenLabel.separator(for: Locale(identifier: id))

        #expect(!separator.isEmpty)
        #expect(separator.count <= 3, "\(id): \"\(separator)\"")
    }

    @Test("English and German join with a comma, never with their word for \"and\"")
    func knownSeparators() {
        #expect(SpokenLabel.join(["a", "b", "c"], locale: Locale(identifier: "en")) == "a, b, c")
        #expect(SpokenLabel.join(["a", "b", "c"], locale: Locale(identifier: "de")) == "a, b, c")
    }

    @Test("Empty and missing parts are left out, and a visible \"a · b\" becomes two parts")
    func dropsEmptyParts() {
        let english = Locale(identifier: "en")

        #expect(SpokenLabel.join(["Ana", nil, "", "  "], locale: english) == "Ana")
        #expect(SpokenLabel.join(["10:00 · 60 min", "Ana"], locale: english) == "10:00, 60 min, Ana")
    }

    @Test("Cleaning tidies the spaces a removed mark leaves behind")
    func cleanTidiesSpaces() {
        #expect(SpokenLabel.clean("  Ana \u{2068}Costa\u{2069}  ·  Brow  ") == "Ana Costa Brow")
    }

    @Test("Durations are spelled out for listening, in every localization", arguments: localizations)
    func spokenDuration(id: String) {
        let formatters = Formatters(
            locale: Locale(identifier: id), timeZone: TimeZone(identifier: "UTC") ?? .current, currencyCode: "EUR"
        )
        let spoken = formatters.spokenDuration(minutes: 80)
        let short = formatters.duration(minutes: 80)

        #expect(!spoken.isEmpty)
        #expect(spoken.count > short.count, "\(id): \"\(spoken)\" is not longer than \"\(short)\"")
    }

    @Test("In English the spoken duration says hours and minutes in full")
    func englishSpokenDuration() {
        let formatters = Formatters(
            locale: Locale(identifier: "en_US"), timeZone: TimeZone(identifier: "UTC") ?? .current, currencyCode: "USD"
        )

        #expect(formatters.spokenDuration(minutes: 80) == "1 hour, 20 minutes")
        #expect(formatters.spokenDuration(minutes: 45) == "45 minutes")
    }

    @Test("A bar title keeps its argument and has no isolate mark, in every localization", arguments: localizations)
    func barTitleHasNoMarks(id: String) {
        let term = BidiIsolate.wrap("Ana")
        let title = LocalizedStringResource("clientEdit.title", defaultValue: "Edit \(term)")
            .barTitle(in: Locale(identifier: id))

        #expect(title.contains("Ana"), "\(id): \(title)")
        #expect(!title.unicodeScalars.contains { (0x2066...0x2069).contains($0.value) }, "\(id): \(title)")
    }
}
