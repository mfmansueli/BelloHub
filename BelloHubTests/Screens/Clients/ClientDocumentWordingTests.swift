//
//  ClientDocumentWordingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientDocumentWording")
struct ClientDocumentWordingTests {
    private let locale = Locale(identifier: "en")
    private var formatters: Formatters { Formatters(locale: locale, timeZone: .gmt, currencyCode: "USD") }

    @Test("A kept consent says how it came: here, by link or on paper (#11)")
    func consentLines() {
        let here = makeConsentRecord(daysAgo: 1, source: .inPerson)
        let link = makeConsentRecord(daysAgo: 1, source: .link)
        let paper = makeConsentRecord(daysAgo: 1)
        let line = { (record: ConsentRecord) in
            ClientDocumentWording.consentLine(record, formatters: formatters, locale: locale)
        }
        #expect(line(here).hasPrefix("Signed here"))
        #expect(line(link).hasPrefix("Signed by link"))
        #expect(line(paper).hasPrefix("Signed paper"))
    }

    @Test("The health form row carries its review month while current, and says when it is due (decision 3)")
    func healthFormReview() {
        let form = makeHealthForm(signedAt: TestClock.days(-30))
        let current = ClientDocumentWording.healthFormLine(
            form, formatters: formatters, locale: locale, review: .current(dueAt: TestClock.days(150))
        )
        let due = ClientDocumentWording.healthFormLine(
            form, formatters: formatters, locale: locale, review: .due(dueAt: TestClock.days(-1))
        )
        #expect(current.hasPrefix("Answered") && current.contains("review in"))
        #expect(due.hasPrefix("Health form: review was due"))
    }

    @Test("A patch test reads as its product and result; a waiting one says when it can be read")
    func patchLines() {
        var test = PatchTest(
            id: UUID(), clientID: UUID(), testedAt: TestClock.days(-3), observedHours: 48, product: "Gel polish",
            area: nil, result: .noReaction, notes: nil
        )
        #expect(ClientDocumentWording.patchLine(test, formatters: formatters, locale: locale)
            .contains("no reaction"))
        test.result = nil
        #expect(ClientDocumentWording.patchLine(test, formatters: formatters, locale: locale)
            .hasPrefix("Ready to check"))
        #expect(ClientDocumentWording.title(of: .patchTest(test), locale: locale) == "Gel polish")
    }

    @Test("The review month carries the year only when it is not this year's")
    func monthName() {
        let calendar = Calendar(identifier: .gregorian)
        let now = TestClock.now
        let thisYear = ClientDocumentWording.monthName(now, locale: locale, now: now)
        let next = calendar.date(byAdding: .year, value: 1, to: now) ?? now
        let nextYear = ClientDocumentWording.monthName(next, locale: locale, now: now)
        #expect(!thisYear.contains(String(calendar.component(.year, from: now))))
        #expect(nextYear.contains(String(calendar.component(.year, from: next))))
    }
}
