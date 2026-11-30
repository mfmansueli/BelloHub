//
//  FormattersPhoneClockTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("Formatters+PhoneClock")
struct FormattersPhoneClockTests {
    private let saoPaulo = TimeZone(identifier: "America/Sao_Paulo") ?? .gmt
    private let lisbon = TimeZone(identifier: "Europe/Lisbon") ?? .gmt
    /// 2026-11-30 00:07 in Lisbon (UTC+0 in winter), 2026-11-29 21:07 in São Paulo.
    private let moment = Date(timeIntervalSince1970: 1_796_000_000)

    private func business() -> Formatters {
        Formatters(locale: Locale(identifier: "pt_BR"), timeZone: saoPaulo, currencyCode: "BRL")
    }

    @Test("A moment on the iPhone reads on the iPhone's clock, not the business one")
    func phoneClockUsesThePhoneZone() {
        let phone = business().onPhoneClock(lisbon)
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = lisbon
        let parts = calendar.dateComponents([.hour, .minute], from: moment)
        let expected = String(format: "%02d:%02d", parts.hour ?? 0, parts.minute ?? 0)
        #expect(phone.time(moment) == expected)
        #expect(business().time(moment) != expected, "the business clock is another zone in this case")
    }

    @Test("Weeks spelled out for a chip, in the reader's language")
    func weeksSpelled() {
        let english = Formatters(locale: Locale(identifier: "en_US"), timeZone: lisbon, currencyCode: "USD")
        #expect(english.weeksSpelled(4) == "4 weeks")
        #expect(english.weeksSpelled(1) == "1 week")
    }

    @Test("The phone clock keeps the language, the currency and the week start")
    func keepsEverythingElse() {
        let base = Formatters(locale: Locale(identifier: "de_DE"), timeZone: saoPaulo, currencyCode: "EUR",
                              firstWeekday: 2)
        let phone = base.onPhoneClock(lisbon)
        #expect(phone.locale == base.locale && phone.currencyCode == "EUR")
        #expect(phone.calendar.firstWeekday == 2 && phone.timeZone == lisbon)
    }
}
