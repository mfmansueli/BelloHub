//
//  PhotoVisitTitleTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PhotoVisitTitle")
struct PhotoVisitTitleTests {
    private let english = Locale(identifier: "en")

    private func formatters(_ locale: String = "en_US") -> Formatters {
        Formatters(
            locale: Locale(identifier: locale), timeZone: TimeZone(identifier: "America/Sao_Paulo") ?? .gmt,
            currencyCode: "BRL"
        )
    }

    private func makeTitle(
        _ source: RecordVisitDate.Source, service: String = "Lash lifting", locale: String = "en_US"
    ) -> PhotoVisitTitle {
        PhotoVisitTitle.make(
            visitDate: RecordVisitDate(date: TestClock.date("2026-09-03 15:00"), source: source), service: service,
            formatters: formatters(locale), now: TestClock.now, locale: Locale(identifier: locale)
        )
    }

    @Test("A visit with its day is titled by the day and the service, with no note")
    func visitDay() {
        let title = makeTitle(.recorded)

        #expect(title.title == "Sep 3 · Lash lifting")
        #expect(title.day == "Sep 3")
        #expect(title.note == nil)
    }

    @Test("The day of the booking counts as the visit day")
    func appointmentDay() {
        #expect(makeTitle(.appointment).note == nil)
    }

    @Test("With no visit day the title stays short and a quieter note says the day was not noted")
    func writtenOnly() {
        let title = makeTitle(.writtenOnly)

        #expect(title.title == "Sep 3 · Lash lifting")
        #expect(title.note == LocalizedStringResource("clientRecord.visit.writtenThatDay").resolved(in: english))
        #expect(title.note?.isEmpty == false)
        #expect(title.title.contains(title.note ?? "-") == false)
    }

    @Test("A service with no name leaves the day alone, with no dangling dot")
    func noService() {
        #expect(makeTitle(.recorded, service: "  ").title == "Sep 3")
    }

    @Test("The day reads in the locale's own order")
    func locale() {
        #expect(makeTitle(.recorded, locale: "pt_BR").title.hasPrefix("3"))
    }
}
