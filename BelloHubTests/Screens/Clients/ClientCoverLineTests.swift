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

    private func line(_ appointments: [Appointment], lastWritten: Date? = nil) -> ClientCoverLine {
        ClientCoverLine.make(
            snapshot: ClientProfileBuilder.make(
                .init(client: client, appointments: appointments), now: TestClock.now, calendar: TestClock.calendar()
            ),
            lastWritten: lastWritten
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
        #expect(line([booked], lastWritten: TestClock.days(-3)) == .next(at: booked.startsAt, isConfirmed: false))
    }

    @Test("With nothing booked, the last time is the latest of her bookings and what was written")
    func last() {
        let past = makeAppointment(clientID: client.id, daysFromNow: -30)
        #expect(line([past]) == .last(past.startsAt))
        #expect(line([past], lastWritten: TestClock.days(-3)) == .last(TestClock.days(-3)))
        #expect(line([], lastWritten: TestClock.days(-3)) == .last(TestClock.days(-3)))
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
