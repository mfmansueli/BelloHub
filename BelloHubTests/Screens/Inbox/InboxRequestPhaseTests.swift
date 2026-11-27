//
//  InboxRequestPhaseTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("InboxRequestPhase")
struct InboxRequestPhaseTests {
    @Test("An unknown booking is loading until the first sync, then missing")
    func unknown() {
        #expect(InboxRequestPhase.booking(nil, isLoading: true, isSending: false) == .loading)
        #expect(InboxRequestPhase.booking(nil, isLoading: false, isSending: false) == .missing)
    }

    @Test("A booking's status maps to what the screen shows",
          arguments: [(IncomingBookingStatus.pendingApproval, InboxRequestPhase.open), (.confirmed, .accepted),
                      (.completed, .accepted), (.noShow, .accepted), (.declined, .declined),
                      (.cancelledByClient, .withdrawn), (.cancelledByPro, .withdrawn)])
    func bookingStatuses(status: IncomingBookingStatus, phase: InboxRequestPhase) {
        let booking = makeIncomingBooking(status: status)
        #expect(InboxRequestPhase.booking(booking, isLoading: false, isSending: false) == phase)
    }

    @Test("An answer on its way wins over the status")
    func sending() {
        let open = makeIncomingBooking()
        #expect(InboxRequestPhase.booking(open, isLoading: false, isSending: true) == .sending)
        #expect(InboxRequestPhase.booking(open, isLoading: false, isSending: false) == .open)
        let confirmed = makeIncomingBooking(status: .confirmed)
        #expect(InboxRequestPhase.booking(confirmed, isLoading: false, isSending: false) == .accepted)
    }

    @Test("A reschedule request maps its status, and a taken time keeps the request answerable")
    func reschedule() {
        let pending = makeRescheduleRequest()
        #expect(InboxRequestPhase.reschedule(pending, isLoading: false, isSending: false, slotTaken: false) == .open)
        #expect(InboxRequestPhase.reschedule(pending, isLoading: false, isSending: false, slotTaken: true)
                == .slotTaken)
        #expect(InboxRequestPhase.reschedule(pending, isLoading: false, isSending: true, slotTaken: true) == .sending)
        #expect(InboxRequestPhase.reschedule(makeRescheduleRequest(status: .accepted), isLoading: false,
                                             isSending: false, slotTaken: false) == .accepted)
        #expect(InboxRequestPhase.reschedule(makeRescheduleRequest(status: .cancelled), isLoading: false,
                                             isSending: false, slotTaken: false) == .withdrawn)
        #expect(InboxRequestPhase.reschedule(nil, isLoading: false, isSending: false, slotTaken: false) == .missing)
        #expect(InboxRequestPhase.slotTaken.canAnswer && InboxRequestPhase.open.canAnswer)
        #expect(!InboxRequestPhase.sending.canAnswer && !InboxRequestPhase.accepted.canAnswer)
    }

    @Test("A request whose visit was canceled or moved is closed, with nothing to answer (JOURNEY-16)")
    func rescheduleVisitChanged() {
        for status in [RescheduleRequest.Status.pending, .cancelled] {
            #expect(InboxRequestPhase.reschedule(makeRescheduleRequest(status: status), isLoading: false,
                                                 isSending: false, slotTaken: false, visitChanged: true)
                    == .visitChanged)
        }
        #expect(InboxRequestPhase.reschedule(makeRescheduleRequest(status: .accepted), isLoading: false,
                                             isSending: false, slotTaken: false, visitChanged: true) == .accepted)
        #expect(!InboxRequestPhase.visitChanged.canAnswer)
    }
}
