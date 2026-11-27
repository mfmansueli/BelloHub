//
//  LegalEffectiveDateTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("LegalEffectiveDate")
struct LegalEffectiveDateTests {
    @Test("The month and year of the version, in the notice's language, as the web build writes them", arguments: [
        ("en", "October 2026"),
        ("en-GB", "October 2026"),
        ("pt-BR", "outubro de 2026"),
        ("pt-PT", "outubro de 2026"),
        ("es", "octubre de 2026"),
        ("es-MX", "octubre de 2026"),
        ("it", "ottobre 2026"),
        ("fr", "octobre 2026"),
        ("de", "Oktober 2026"),
        ("tr", "Ekim 2026"),
        ("id", "Oktober 2026")
    ])
    func monthAndYear(localization: String, expected: String) {
        #expect(LegalEffectiveDate.text(version: "2026-10", localization: localization) == expected)
    }

    @Test("A revision of the same month keeps the month's date")
    func revision() {
        #expect(LegalEffectiveDate.text(version: "2026-10-2", localization: "en") == "October 2026")
        #expect(LegalEffectiveDate.text(version: "2027-01-10", localization: "en") == "January 2027")
    }

    @Test("Arabic and Hindi get their own month name and the year")
    func nonLatinScripts() {
        let arabic = LegalEffectiveDate.text(version: "2026-10", localization: "ar")
        let hindi = LegalEffectiveDate.text(version: "2026-10", localization: "hi")
        #expect(arabic.contains("أكتوبر") && !arabic.contains("October") && arabic.contains("2026"))
        // Compared by scalars: Hindi conjuncts are one grapheme, so a Character prefix would not match.
        #expect(hindi.unicodeScalars.contains { (0x0900...0x097F).contains($0.value) } && !hindi.contains("October"))
    }

    @Test("A version that is not a year and a month is shown as written")
    func malformed() {
        #expect(LegalEffectiveDate.text(version: "draft", localization: "en") == "draft")
        #expect(LegalEffectiveDate.text(version: "2026", localization: "en") == "2026")
        #expect(LegalEffectiveDate.text(version: "2026-13", localization: "en") == "2026-13")
    }
}
