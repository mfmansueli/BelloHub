//
//  FormLinkLineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FormLinkLine")
struct FormLinkLineTests {
    private let formatters = Formatters(
        locale: Locale(identifier: "en_US"), timeZone: TestClock.saoPaulo, currencyCode: "USD"
    )
    private let locale = Locale(identifier: "en_US")

    private func line(_ link: FormLink, now: Date = TestClock.now) -> String? {
        FormLinkLine.line(of: link, formatters: formatters, now: now, locale: locale)
    }

    @Test("Sent, then opened; not sent yet; expired; nothing for an answered link (P6, A23a)")
    func lines() {
        let yesterday = TestClock.days(-1)
        let sent = makeFormLink(createdAt: yesterday, sharedAt: yesterday)
        let opened = FormLinkRules.opened(sent, at: TestClock.date("2026-10-01 09:12"))
        var answered = sent
        answered.answeredAt = TestClock.now

        #expect(line(sent) == "Sent yesterday")
        #expect(line(opened)?.hasPrefix("Sent yesterday · opened today") == true)
        #expect(line(makeFormLink(createdAt: yesterday)) == "Not sent yet")
        #expect(line(sent, now: sent.expiresAt.addingTimeInterval(86_400)) == "Expired yesterday")
        #expect(line(answered) == nil)
    }
}
