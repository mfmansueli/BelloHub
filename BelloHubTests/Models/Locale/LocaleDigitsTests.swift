//
//  LocaleDigitsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("LocaleDigits")
struct LocaleDigitsTests {
    /// 2026-10-01 12:00 UTC: 15:00 in Riyadh (UTC+3). Every expectation uses that zone, so only the locale changes.
    private static let instant = Date(timeIntervalSince1970: 1_790_856_000)
    private static let arabicIndic = CharacterSet(charactersIn: "\u{0660}\u{0661}\u{0662}\u{0663}\u{0664}"
        + "\u{0665}\u{0666}\u{0667}\u{0668}\u{0669}\u{06F0}\u{06F1}\u{06F2}\u{06F3}\u{06F4}\u{06F5}\u{06F6}"
        + "\u{06F7}\u{06F8}\u{06F9}")

    private static func makeLocale(_ identifier: String) -> Locale {
        LocaleDigits.westernInArabic(Locale(identifier: identifier))
    }

    private static func makeFormatters(_ identifier: String, currency: String = "SAR") -> Formatters {
        let zone = TimeZone(identifier: "Asia/Riyadh") ?? .gmt
        return Formatters(locale: makeLocale(identifier), timeZone: zone, currencyCode: currency)
    }

    private static func isWestern(_ text: String) -> Bool {
        !text.unicodeScalars.contains { arabicIndic.contains($0) }
    }

    // MARK: - Arabic

    @Test("Arabic writes 15:00, 123 and a price in Western digits", arguments: ["ar_SA", "ar_EG", "ar_QA", "ar"])
    func westernDigits(identifier: String) {
        let formatters = Self.makeFormatters(identifier)
        let texts = [
            formatters.time(Self.instant, use24Hour: true), formatters.time(Self.instant), formatters.number(123),
            formatters.money(1234.5), formatters.moneyTotal(240), formatters.shortDate(Self.instant),
            formatters.weekdayDayMonth(Self.instant), formatters.minutes(90)
        ]

        #expect(formatters.time(Self.instant, use24Hour: true) == "15:00")
        #expect(formatters.number(123) == "123")
        #expect(formatters.money(1234.5).contains("1,234.50"))
        #expect(texts.allSatisfy(Self.isWestern), "\(texts)")
        #expect(formatters.locale.numberingSystem.identifier == "latn")
    }

    @Test("Only the digits change: the region keeps its separators, its clock and its other keywords")
    func regionIsKept() {
        let morocco = Self.makeFormatters("ar_MA", currency: "MAD")
        let saudi = Self.makeLocale("ar_SA@calendar=islamic-umalqura")

        #expect(morocco.locale.region?.identifier == "MA")
        #expect(morocco.money(1234.5).contains("1.234,50"))
        #expect(morocco.time(Self.instant) == "15:00")
        #expect(saudi.region?.identifier == "SA")
        #expect(saudi.identifier.contains("calendar=islamic-umalqura"))
        #expect(saudi.numberingSystem.identifier == "latn")
    }

    @Test("Her own Numbers choice in iOS Language & Region is kept",
          arguments: ["ar_SA@numbers=arab", "ar@numbers=arab"])
    func explicitChoiceIsKept(identifier: String) {
        let device = Locale(identifier: identifier)

        #expect(LocaleDigits.westernInArabic(device) == device)
        #expect(Self.makeFormatters(identifier).number(123) == "\u{0661}\u{0662}\u{0663}")
    }

    @Test("Every other language is left exactly as it was",
          arguments: ["en_US", "pt_BR", "hi_IN", "hi_IN@numbers=deva", "fr_FR", "de_AT", "tr_TR", "fa_IR"])
    func otherLanguagesUntouched(identifier: String) {
        let locale = Locale(identifier: identifier)
        #expect(LocaleDigits.westernInArabic(locale) == locale)
    }

    @Test("A price typed with an Arabic keyboard still reads under the Western-digit locale")
    func typedPrice() {
        let locale = Self.makeLocale("ar_SA")

        #expect(PriceInput("\u{0661}\u{0662}\u{0660}\u{066B}\u{0665}\u{0660}", locale: locale).amount == 120.5)
        #expect(PriceInput("120.50", locale: locale).amount == 120.5)
    }

    // MARK: - Where the app builds its locales

    @Test("The interface locale is Western in Arabic from any iPhone, and keeps her explicit choice")
    func interfaceLocale() {
        for device in ["ar_SA", "ar_EG", "en_US", "pt_BR"] {
            let locale = InterfaceLanguage.locale(for: .ar, device: Locale(identifier: device))
            #expect(locale.numberingSystem.identifier == "latn", "\(device)")
            #expect(AppLocalization(resolving: locale) == .ar)
        }
        #expect(InterfaceLanguage.locale(for: .ar, device: Locale(identifier: "ar_MA")).region?.identifier == "MA")
        let explicit = Locale(identifier: "ar_SA@numbers=arab")
        #expect(InterfaceLanguage.locale(for: .ar, device: explicit) == explicit)
    }

    @Test("Each localization's own locale (tests, previews, snapshots, messages) agrees with the interface",
          arguments: AppLocalization.allCases)
    func localizationLocale(localization: AppLocalization) {
        if localization == .ar {
            #expect(localization.locale.numberingSystem.identifier == "latn")
        } else {
            #expect(localization.locale == Locale(identifier: localization.rawValue))
        }
    }
}
