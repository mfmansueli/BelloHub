//
//  PhotoMonthSpanTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("Formatters.monthSpan")
struct PhotoMonthSpanTests {
    private func span(_ from: String, _ to: String, locale: String = "en_US") -> String {
        Formatters(locale: Locale(identifier: locale), timeZone: TestClock.saoPaulo, currencyCode: "USD")
            .monthSpan(from: TestClock.date(from), to: TestClock.date(to), now: TestClock.now)
    }

    @Test("Two months of this year read without the year, in either order")
    func thisYear() {
        #expect(span("2026-06-10 10:00", "2026-09-02 10:00") == span("2026-09-02 10:00", "2026-06-10 10:00"))
        let text = span("2026-06-10 10:00", "2026-09-02 10:00")
        #expect(text.contains("Jun") && text.contains("Sep") && !text.contains("2026"))
    }

    @Test("One month is said once; another year says it")
    func sameMonthAndOtherYear() {
        #expect(span("2026-09-02 10:00", "2026-09-20 10:00") == "Sep")
        #expect(span("2026-09-02 10:00", "2026-09-02 10:00") == "Sep")
        #expect(span("2025-11-02 10:00", "2026-01-20 10:00").contains("2025"))
        #expect(span("2025-11-02 10:00", "2025-11-20 10:00").contains("2025"))
    }
}
