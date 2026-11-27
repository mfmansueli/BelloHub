//
//  LinkVisitChangeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Which of her changes to a link visit the server must hear about (fix-booking-status).
@Suite("LinkVisitChange")
struct LinkVisitChangeTests {
    private func makeVisit(bookingID: String? = "bk-1") -> Appointment {
        Appointment(
            clientID: UUID(), serviceName: "Glow", startsAt: TestClock.now,
            endsAt: TestClock.now.addingTimeInterval(3_600),
            status: .confirmed, origin: bookingID == nil ? .manual : .bookingLink, bookingID: bookingID,
            createdAt: TestClock.days(-2)
        )
    }

    @Test("Cancel, move, no-show, forgive and a close are sent; a note or a manual visit are not")
    func changes() {
        let visit = makeVisit()
        let later = TestClock.now.addingTimeInterval(86_400)
        let cancelled = AppointmentTransitions.cancelled(
            visit, by: .professional, policy: .standard, now: TestClock.now
        )
        let moved = AppointmentTransitions.rescheduled(visit, to: later, now: TestClock.now)
        let missed = AppointmentTransitions.noShow(visit, forgive: false, now: TestClock.now)
        let forgiven = AppointmentTransitions.noShow(missed, forgive: true, now: TestClock.now)
        let closed = AppointmentTransitions.completed(visit, now: TestClock.now)
        var noted = visit
        noted.privateNote = "Bring the patch test"
        let manual = makeVisit(bookingID: nil)

        #expect(LinkVisitChange.change(from: visit, to: cancelled) == .cancelled(bookingID: "bk-1", by: .professional))
        let clientAsked = AppointmentTransitions.cancelled(visit, by: .client, policy: .standard, now: TestClock.now)
        #expect(LinkVisitChange.change(from: visit, to: clientAsked) == .cancelled(bookingID: "bk-1", by: .client))
        #expect(LinkVisitChange.change(from: visit, to: moved) == .moved(bookingID: "bk-1", startsAt: later))
        #expect(LinkVisitChange.change(from: visit, to: missed) == .noShow(
            bookingID: "bk-1", clientID: visit.clientID, markID: visit.id, markedAt: TestClock.now, forgiven: false
        ))
        #expect(LinkVisitChange.change(from: missed, to: forgiven) == .noShowForgiven(
            bookingID: "bk-1", clientID: visit.clientID, markID: visit.id
        ))
        #expect(LinkVisitChange.change(from: visit, to: closed) == .closed(
            BookingClose(bookingId: "bk-1", outcome: .completed)
        ))
        #expect(LinkVisitChange.change(from: visit, to: noted) == nil)
        #expect(LinkVisitChange.change(
            from: manual,
            to: AppointmentTransitions.cancelled(manual, by: .client, policy: .standard, now: TestClock.now)
        ) == nil)
    }

    @Test("Undoing a no-show or her cancel is sent as such (WORK-06)")
    func undos() {
        let visit = makeVisit()
        let missed = AppointmentTransitions.noShow(visit, forgive: false, now: TestClock.now)
        let cancelled = AppointmentTransitions.cancelled(
            visit, by: .professional, policy: .standard, now: TestClock.now
        )

        #expect(LinkVisitChange.change(from: missed, to: AppointmentTransitions.reopened(missed, now: TestClock.now))
            == .noShowUndone(bookingID: "bk-1", clientID: visit.clientID, markID: visit.id))
        #expect(LinkVisitChange.change(
            from: cancelled, to: AppointmentTransitions.reopened(cancelled, now: TestClock.now)
        ) == .restored(bookingID: "bk-1"))
    }

    @Test("A new service in Edit visit is sent with the new end, her catalog only (WORK-07)")
    func serviceChanged() throws {
        let visit = makeVisit()
        let service = Service(name: "Deep Cleansing", durationMinutes: 90)
        let edited = AppointmentEditRules.edited(visit, service: service, note: "private")

        guard case .serviceChanged(let change) = LinkVisitChange.change(from: visit, to: edited) else {
            Issue.record("expected a service change")
            return
        }
        #expect(change.bookingId == "bk-1" && change.serviceName == "Deep Cleansing")
        #expect(change.serviceId == service.id.uuidString.lowercased())
        #expect(change.serviceMinutes == 90 && change.guestCount == 0 && change.addOns.isEmpty)
        #expect(change.endsAt == TestClock.now.addingTimeInterval(90 * 60))
        let body = try #require(String(data: try JSONEncoder().encode(change), encoding: .utf8))
        #expect(!body.contains("private"), "her note never leaves the iPhone")
    }

    @Test("Her close, its undo and a no-show corrected into completed are sent (JOURNEY-04)")
    func closes() {
        let visit = makeVisit()
        let done = AppointmentTransitions.completed(visit, now: TestClock.now)
        let missed = AppointmentTransitions.noShow(visit, forgive: false, now: TestClock.now)
        let cancelled = AppointmentTransitions.cancelled(
            visit, by: .professional, policy: .standard, now: TestClock.now
        )

        #expect(LinkVisitChange.change(from: done, to: AppointmentTransitions.reopened(done, now: TestClock.now))
            == .closed(BookingClose(bookingId: "bk-1", outcome: .reopened)))
        #expect(LinkVisitChange.change(from: missed, to: AppointmentTransitions.completed(missed, now: TestClock.now))
            == .noShowCorrected(bookingID: "bk-1", clientID: visit.clientID, markID: visit.id))
        #expect(LinkVisitChange.change(from: done, to: AppointmentTransitions.noShow(done, forgive: false,
                                                                                    now: TestClock.now))
            == .noShow(bookingID: "bk-1", clientID: visit.clientID, markID: visit.id, markedAt: TestClock.now,
                       forgiven: false))
        #expect(LinkVisitChange.change(from: done, to: done) == nil)
        #expect(LinkVisitChange.change(
            from: cancelled, to: AppointmentTransitions.completed(cancelled, now: TestClock.now)
        ) == nil, "the server keeps a cancel; a close of a cancelled visit is not sent")
    }

    @Test("A close kept in the outbound queue reads back the same and goes with its booking")
    func closeInTheQueue() throws {
        let close = BookingClose(bookingId: "bk-1", outcome: .noShow)
        let action = OutboundAction(kind: .closeBookingByOwner(close), createdAt: TestClock.now)
        let decoded = try JSONDecoder().decode(OutboundAction.self, from: try JSONEncoder().encode(action))

        #expect(decoded == action)
        #expect(action.kind.changedBookingID == "bk-1")
        #expect(action.aggregate == OutboundAction(kind: .cancelBookingByOwner(bookingId: "bk-1"),
                                                   createdAt: TestClock.now).aggregate)
    }

    @Test("\"She confirmed\" on a link visit is sent once; on a manual visit it stays on the phone (D62-8)")
    func clientConfirmed() {
        let visit = makeVisit()
        var confirmed = visit
        confirmed.clientConfirmedAt = TestClock.now
        var manual = makeVisit(bookingID: nil)
        let manualBefore = manual
        manual.clientConfirmedAt = TestClock.now

        #expect(LinkVisitChange.change(from: visit, to: confirmed) == .clientConfirmed(bookingID: "bk-1"))
        #expect(LinkVisitChange.change(from: confirmed, to: confirmed) == nil)
        #expect(LinkVisitChange.change(from: manualBefore, to: manual) == nil)
    }
}
