//
//  BookingServiceChangeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The new service of a link visit as `updateBookingByOwner` takes it (WORK-07).
@Suite("BookingServiceChange")
struct BookingServiceChangeTests {
    private func makeVisit(totalMinutes: Int = 60, serviceMinutes: Int? = 60, guests: Int? = nil) -> Appointment {
        var visit = Appointment(
            clientID: UUID(), serviceName: "Glow", startsAt: TestClock.now,
            endsAt: TestClock.now.addingTimeInterval(TimeInterval(totalMinutes * 60)), totalMinutes: totalMinutes,
            status: .confirmed, origin: .bookingLink, bookingID: "bk-1", createdAt: TestClock.days(-2)
        )
        visit.serviceMinutes = serviceMinutes
        visit.guestCount = guests
        return visit
    }

    @Test("Takes the stored service length, else splits the visit's length between the client and her guests")
    func serviceMinutes() {
        #expect(BookingServiceChange.serviceMinutes(of: makeVisit(totalMinutes: 120, serviceMinutes: 50)) == 50)
        #expect(BookingServiceChange.serviceMinutes(of: makeVisit(totalMinutes: 120, serviceMinutes: nil, guests: 1))
            == 60)
        #expect(BookingServiceChange.serviceMinutes(of: makeVisit(totalMinutes: 61, serviceMinutes: nil, guests: 1))
            == nil)
    }

    @Test("Needs a booking and a length the server accepts")
    func needsABookingAndALength() {
        var manual = makeVisit()
        manual.bookingID = nil

        #expect(BookingServiceChange(appointment: manual) == nil)
        #expect(BookingServiceChange(appointment: makeVisit(totalMinutes: 4, serviceMinutes: 4)) == nil)
        #expect(BookingServiceChange(appointment: makeVisit(totalMinutes: 120, serviceMinutes: nil, guests: 1))?
            .guestCount == 1)
    }
}
