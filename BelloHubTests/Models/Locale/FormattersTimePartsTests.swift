//
//  FormattersTimePartsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The clock and its AM or PM apart, for a narrow column.
@Suite("Formatters time parts")
struct FormattersTimePartsTests {
    private func parts(_ locale: String) -> (clock: String, period: String?) {
        Formatters(locale: Locale(identifier: locale), timeZone: TestClock.saoPaulo, currencyCode: "BRL")
            .timeParts(TestClock.date("2026-10-01 18:30"))
    }

    @Test("A 12-hour clock gives both parts; a 24-hour one gives the clock alone")
    func parts() {
        #expect(parts("en_US").clock == "6:30")
        #expect(parts("en_US").period == "PM")
        #expect(parts("pt_BR").clock == "18:30")
        #expect(parts("pt_BR").period == nil)
    }

    @Test("The two parts together are the app's own time, in every localization", arguments: AppLocalization.allCases)
    func whole(localization: AppLocalization) {
        let formatters = Formatters(locale: localization.locale, timeZone: TestClock.saoPaulo, currencyCode: "BRL")
        let date = TestClock.date("2026-10-01 18:30")
        let parts = formatters.timeParts(date)
        let both = parts.clock + (parts.period ?? "")
        #expect(Set(both.filter { !$0.isWhitespace }) == Set(formatters.time(date).filter { !$0.isWhitespace }))
    }
}
