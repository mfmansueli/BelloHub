//
//  ClientRecordNextStepTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientRecordNextStep")
struct ClientRecordNextStepTests {
    private let client = Client(name: "Ana Costa", phoneE164: "+5511981234410", createdAt: TestClock.days(-100))

    private func step(
        _ appointments: [Appointment], hasRecordedVisits: Bool = false, hasBookingLink: Bool = true
    ) -> ClientRecordNextStep {
        let snapshot = ClientProfileBuilder.make(
            .init(client: client, appointments: appointments), now: TestClock.now, calendar: TestClock.calendar()
        )
        return ClientRecordNextStep.make(
            snapshot: snapshot, hasRecordedVisits: hasRecordedVisits, hasBookingLink: hasBookingLink
        )
    }

    @Test("On the day of her visit the main action is Register visit, also once it started")
    func visitDay() {
        let earlierToday = makeAppointment(clientID: client.id, daysFromNow: 0, hour: 9, status: .booked)
        #expect(step([earlierToday]) == ClientRecordNextStep(primary: .registerVisit, secondary: []))
    }

    @Test("With a visit ahead the main action is a message about it, Register visit beside it")
    func visitAhead() {
        let past = makeAppointment(clientID: client.id, daysFromNow: -30)
        let ahead = makeAppointment(clientID: client.id, daysFromNow: 5, status: .confirmed)
        #expect(step([past, ahead]) == ClientRecordNextStep(
            primary: .messageAbout(appointmentID: ahead.id), secondary: [.registerVisit]
        ))
    }

    @Test("With nothing booked the main action is Book; a client never seen is also offered the booking link")
    func nothingBooked() {
        let past = makeAppointment(clientID: client.id, daysFromNow: -30)
        #expect(step([past]) == ClientRecordNextStep(primary: .book, secondary: [.registerVisit]))
        #expect(step([]) == ClientRecordNextStep(primary: .book, secondary: [.registerVisit, .sendBookingLink]))
        #expect(step([], hasRecordedVisits: true).secondary == [.registerVisit], "a walk-in was seen")
        #expect(step([], hasBookingLink: false).secondary == [.registerVisit], "no link, nothing to send")
    }

    @Test("A canceled visit today does not make today a visit day")
    func canceledToday() {
        let canceled = makeAppointment(clientID: client.id, daysFromNow: 0, hour: 15, status: .cancelled)
        #expect(step([canceled]).primary == .book)
    }
}
