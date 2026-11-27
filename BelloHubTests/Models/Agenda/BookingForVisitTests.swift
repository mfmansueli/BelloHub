//
//  BookingForVisitTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("BookingForVisit")
struct BookingForVisitTests {
    private let clientID = UUID()

    private func booking(hour: Int, daysFromNow: Int = 0, status: AppointmentStatus = .booked) -> Appointment {
        makeAppointment(clientID: clientID, daysFromNow: daysFromNow, hour: hour, status: status)
    }

    private func match(_ visits: [Appointment], records: [TreatmentRecord] = []) -> BookingForVisit.Match {
        BookingForVisit.match(
            appointments: visits, records: records, now: TestClock.now, calendar: TestClock.calendar()
        )
    }

    @Test("The one booking of today that has started or starts within the hour is this visit")
    func oneFits() {
        let morning = booking(hour: 11)
        let evening = booking(hour: 18)
        #expect(match([morning, evening]) == .one(morning))
        #expect(match([booking(hour: 12)]) != .none, "starting now counts")
    }

    @Test("Two bookings that fit are a question, earliest first")
    func severalFit() {
        let early = booking(hour: 9)
        let late = booking(hour: 11)
        #expect(match([late, early]) == .several([early, late]))
    }

    @Test("Another day, a booking far ahead, a cancelled or missed one, or one already written is not this visit")
    func nothingFits() {
        let written = booking(hour: 11)
        let record = TreatmentRecord(
            clientID: clientID, appointmentID: written.id, serviceName: "Glow", createdAt: TestClock.now,
            status: .finalized
        )
        let others = [
            booking(hour: 11, daysFromNow: -1), booking(hour: 18), booking(hour: 10, status: .cancelled),
            booking(hour: 10, status: .noShow)
        ]
        #expect(match(others + [written], records: [record]) == .none)
    }

    @Test("A record left without a booking can be linked to the bookings of its own day, the record itself excluded")
    func candidatesForRepair() {
        let completed = booking(hour: 9, daysFromNow: -3, status: .completed)
        let record = TreatmentRecord(
            clientID: clientID, appointmentID: nil, serviceName: "Glow", createdAt: TestClock.days(-3),
            status: .finalized
        )
        let found = BookingForVisit.candidates(
            appointments: [completed, booking(hour: 9)], records: [record], day: TestClock.days(-3),
            excluding: record.id, calendar: TestClock.calendar()
        )
        #expect(found == [completed])
    }
}
