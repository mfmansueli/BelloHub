//
//  RequestedTimeCheckTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("RequestedTimeCheck")
struct RequestedTimeCheckTests {
    private let request = makeRescheduleRequest(bookingID: "bk-1")

    private func makeVisit(
        at start: Date, minutes: Int = 60, status: AppointmentStatus = .booked, bookingID: String? = nil
    ) -> Appointment {
        var visit = makeAppointment(clientID: UUID(), daysFromNow: 0, status: status)
        visit.startsAt = start
        visit.endsAt = start.addingTimeInterval(TimeInterval(minutes * 60))
        visit.bookingID = bookingID
        return visit
    }

    @Test("An empty calendar at the asked time reads free; the visit being moved never counts")
    func free() {
        let own = makeVisit(at: request.requestedStart, bookingID: "bk-1")
        let before = makeVisit(at: request.requestedStart.addingTimeInterval(-3_600))
        #expect(RequestedTimeCheck.make(request: request, visits: [own, before], blocks: []) == .free)
    }

    @Test("Another visit that holds time, or a block, is said")
    func busy() {
        let other = makeVisit(at: request.requestedStart.addingTimeInterval(1_800))
        #expect(RequestedTimeCheck.make(request: request, visits: [other], blocks: []) == .otherVisit)
        let cancelled = makeVisit(at: request.requestedStart, status: .cancelled)
        let block = TimeBlock(
            id: UUID(), startsAt: request.requestedStart, endsAt: request.requestedEnd, reason: nil
        )
        #expect(RequestedTimeCheck.make(request: request, visits: [cancelled], blocks: [block]) == .blocked)
    }
}
