//
//  AlertBlockIDsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AlertBlockIDs")
struct AlertBlockIDsTests {
    @Test("The cards are listed requests first, then the waitlist, the mailbox, the upcoming visit and the queue")
    func order() {
        let inbox = InboxAlerts(
            bookingRequests: [makeIncomingBooking(id: "b1")], reschedules: [makeRescheduleRequest(id: "r1")],
            waitingCount: 2, hasOpenTime: false
        )
        let mailbox = MailboxAlerts(
            items: [.unopened(id: "m1")],
            imported: [MailboxAlerts.Imported(id: "f1", clientID: UUID(), formID: UUID(), name: "Ana")]
        )

        let ids = AlertBlockIDs.make(list: AlertsList(upcomingVisit: nil), inbox: inbox, mailbox: mailbox)

        // Health forms are answers to review (P6).
        #expect(ids == ["request.b1", "reschedule.r1", "waitlist", "mailbox.m1"])
    }

    @Test("Attention cards come first and booking activity follows the requests")
    func attentionAndActivity() {
        let inbox = InboxAlerts(
            bookingRequests: [makeIncomingBooking(id: "b1")], reschedules: [], waitingCount: 0, hasOpenTime: false
        )
        let overlap = BookingAttentionAlerts.Overlap(
            id: "o1", clientName: "Ana", startsAt: TestClock.now, appointmentID: UUID()
        )
        let attention = BookingAttentionAlerts(refusedMoves: [], overlaps: [overlap])
        let activity = BookingActivity(
            items: [.init(id: "bk-9", kind: .booked, clientName: "Ana", startsAt: TestClock.now, visitID: nil)],
            moreCount: 0
        )

        let ids = AlertBlockIDs.make(
            list: AlertsList(upcomingVisit: nil), inbox: inbox, mailbox: .empty, attention: attention,
            activity: activity
        )

        #expect(ids == ["overlap.o1", "request.b1", "activity.bk-9"])
    }

    @Test("To finish leads: the visits to close and the records owed come before the answers and the requests")
    func toFinishFirst() {
        let client = UUID()
        let visit = Appointment(
            clientID: client, serviceName: "Glow", startsAt: TestClock.now,
            endsAt: TestClock.now.addingTimeInterval(60), createdAt: TestClock.now
        )
        let record = RecordPending.Item(
            kind: .draft, clientID: client, appointmentID: visit.id, recordID: nil, serviceID: nil,
            serviceName: "Glow", date: TestClock.now
        )
        let inbox = InboxAlerts(
            bookingRequests: [makeIncomingBooking(id: "b1")], reschedules: [], waitingCount: 0, hasOpenTime: false
        )

        let ids = AlertBlockIDs.make(
            list: AlertsList(upcomingVisit: nil), inbox: inbox, mailbox: .empty,
            records: RecordPending(items: [record]), toClose: [visit], answers: ["a1"]
        )

        #expect(ids == ["toClose.\(visit.id.uuidString)", "records.\(record.id)", "answer.a1", "request.b1"])
    }

    @Test("Answering a request removes only its card")
    func answered() {
        let both = InboxAlerts(
            bookingRequests: [makeIncomingBooking(id: "a"), makeIncomingBooking(id: "b")], reschedules: [],
            waitingCount: 0, hasOpenTime: false
        )
        let one = InboxAlerts(
            bookingRequests: [makeIncomingBooking(id: "b")], reschedules: [], waitingCount: 0, hasOpenTime: false
        )
        let list = AlertsList(upcomingVisit: nil)

        let before = AlertBlockIDs.make(list: list, inbox: both, mailbox: .empty)
        let after = AlertBlockIDs.make(list: list, inbox: one, mailbox: .empty)

        #expect(MotionChange.rowChange(from: before, to: after) == .init(inserted: 0, removed: 1, isReorder: false))
    }

    @Test("Nothing to say is no identity at all")
    func empty() {
        #expect(AlertBlockIDs.make(
            list: AlertsList(upcomingVisit: nil), inbox: .empty, mailbox: .empty
        ).isEmpty)
    }
}
