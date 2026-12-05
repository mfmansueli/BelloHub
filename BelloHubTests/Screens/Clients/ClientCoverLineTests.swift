//
//  ClientCoverLineTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientCoverLine")
struct ClientCoverLineTests {
    private let client = Client(name: "Ana Costa", createdAt: TestClock.days(-100))

    private func line(_ appointments: [Appointment], written: VisitSummary? = nil) -> ClientCoverLine {
        ClientCoverLine.make(
            snapshot: ClientProfileBuilder.make(
                .init(client: client, appointments: appointments), now: TestClock.now, calendar: TestClock.calendar()
            ),
            visits: .init(previousVisit: written)
        )
    }

    @Test("A visit today says its time and service, before anything else")
    func today() {
        let today = makeAppointment(clientID: client.id, daysFromNow: 0, hour: 9, status: .booked)
        let ahead = makeAppointment(clientID: client.id, daysFromNow: 5)
        #expect(line([today, ahead]) == .today(at: today.startsAt, service: today.serviceName))
    }

    @Test("A visit ahead says its day and whether she confirmed")
    func ahead() {
        let confirmed = makeAppointment(clientID: client.id, daysFromNow: 5, status: .confirmed)
        #expect(line([confirmed]) == .next(at: confirmed.startsAt, isConfirmed: true))
        let booked = makeAppointment(clientID: client.id, daysFromNow: 5, status: .booked)
        let written = makeVisitSummary(performedAt: TestClock.days(-3))
        #expect(line([booked], written: written) == .next(at: booked.startsAt, isConfirmed: false))
    }

    @Test("With nothing booked, the last time opens what was written, or the booking with nothing written")
    func last() {
        let past = makeAppointment(clientID: client.id, daysFromNow: -30)
        let written = makeVisitSummary(performedAt: TestClock.days(-3))
        #expect(line([past]) == .last(.unwritten(past)))
        #expect(line([past], written: written) == .last(.written(written)))
        #expect(line([], written: written) == .last(.written(written)))
    }

    @Test("A booking after the last written visit, with nothing written, is the last time")
    func unwrittenAfter() {
        let written = makeVisitSummary(performedAt: TestClock.days(-30))
        let booking = makeAppointment(clientID: client.id, daysFromNow: -3)
        let snapshot = ClientProfileBuilder.make(
            .init(client: client, appointments: [booking]), now: TestClock.now, calendar: TestClock.calendar()
        )
        let made = ClientCoverLine.make(
            snapshot: snapshot, visits: .init(previousVisit: written, lastBooking: booking)
        )
        #expect(made == .last(.unwritten(booking)))
    }

    @Test("Never seen: first time with you")
    func firstTime() {
        #expect(line([]) == .firstTime)
        let parts = ClientCoverLine.firstTime.parts(
            formatters: Formatters(locale: Locale(identifier: "en"), timeZone: .gmt, currencyCode: "EUR"),
            locale: Locale(identifier: "en"), now: TestClock.now
        )
        #expect(parts == ["First time with you"])
    }
}
