//
//  AppointmentNoticeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AppointmentNotice")
struct AppointmentNoticeTests {
    private let start = TestClock.now.addingTimeInterval(86_400)

    private func makeVisit(
        _ status: AppointmentStatus = .booked, sync: ManualBookingSyncIssue? = nil, refused: Bool = false
    ) -> Appointment {
        var visit = Appointment(
            clientID: UUID(), serviceName: "Facial", startsAt: start, endsAt: start.addingTimeInterval(3600),
            status: status, createdAt: TestClock.days(-1)
        )
        visit.manualBookingSyncIssue = sync
        if refused {
            visit.moveRefusal = LinkMoveRefusal(
                attemptedStart: start.addingTimeInterval(7200), reason: .timeTaken, refusedAt: TestClock.now
            )
        }
        return visit
    }

    @Test("A visit with nothing wrong has no notice")
    func none() {
        #expect(AppointmentNotice.ordered(for: makeVisit()).isEmpty)
    }

    @Test("The most serious notice comes first: a double booking, then a refused move, then a page retry")
    func order() {
        #expect(AppointmentNotice.ordered(for: makeVisit(sync: .conflict, refused: true)) == [
            .bookingConflict, .moveRefused
        ])
        #expect(AppointmentNotice.ordered(for: makeVisit(sync: .failed, refused: true)) == [
            .moveRefused, .bookingFailed
        ])
    }

    @Test("A closed visit shows no booking notice: there is nothing left to fix")
    func closedVisit() {
        for status in [AppointmentStatus.completed, .cancelled, .noShow] {
            #expect(AppointmentNotice.ordered(for: makeVisit(status, sync: .failed, refused: true)).isEmpty)
        }
    }
}
