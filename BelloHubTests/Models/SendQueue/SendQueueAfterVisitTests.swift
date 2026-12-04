//
//  SendQueueAfterVisitTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What comes after a visit (D176): aftercare 2 hours after it ends, "how did it go?" the next day at 10:00, the offer
/// to rebook after a missed or cancelled visit, and how long each one can still be sent.
@Suite("SendQueuePlanner after a visit")
struct SendQueueAfterVisitTests {
    private let lia = makeQueueClient()
    private let calendar = TestClock.calendar()

    private func fixture(_ visits: [Appointment], now: Date = TestClock.now) -> SendQueueFixture {
        SendQueueFixture(now: now, appointments: visits, clients: [lia])
    }

    // MARK: - Aftercare and how did it go

    @Test("Aftercare is due 2 hours after the visit ends; how did it go, the next day at 10:00")
    func afterVisit() throws {
        let visit = makeQueueVisit(lia, at: "2026-10-01 09:00", status: .completed)
        let queue = fixture([visit]).make()
        let aftercare = try #require(queue.now.first)
        let checkIn = try #require(queue.upcoming.first)

        #expect(aftercare.kind == .aftercare)
        #expect(aftercare.due == TestClock.date("2026-10-01 12:00"))
        #expect(aftercare.expires == TestClock.date("2026-10-03 12:00"), "aftercare can be sent for 2 days")
        #expect(checkIn.kind == .howDidItGo)
        #expect(checkIn.due == TestClock.date("2026-10-02 10:00"))
        #expect(checkIn.expires == TestClock.date("2026-10-05 10:00"), "how did it go can be sent for 3 days")
    }

    @Test("A visit that ended but was not closed still gets its aftercare")
    func notClosed() {
        let visit = makeQueueVisit(lia, at: "2026-10-01 09:00", status: .booked)

        #expect(fixture([visit]).make().now.map(\.kind) == [.aftercare])
    }

    @Test("Her own delay after the visit moves the aftercare")
    func ownDelay() throws {
        var setup = fixture([makeQueueVisit(lia, at: "2026-10-01 09:00", status: .completed)])
        setup.prefs.sendQueue.minutes[SendQueueKind.aftercare.rawValue] = 60
        let item = try #require(setup.items(.aftercare).first)

        #expect(item.due == TestClock.date("2026-10-01 11:00"))
    }

    @Test("Never between 21:00 and 8:00: a late aftercare waits until the morning")
    func night() throws {
        let visit = makeQueueVisit(lia, at: "2026-09-30 18:30", status: .completed)
        let item = try #require(fixture([visit]).items(.aftercare).first)

        #expect(item.due == TestClock.date("2026-10-01 08:00"))
    }

    @Test("How did it go on a day off waits until she is back")
    func dayOffWaits() throws {
        let visit = makeQueueVisit(lia, at: "2026-10-03 10:00", status: .completed)
        let item = try #require(fixture([visit], now: TestClock.date("2026-10-03 15:00")).items(.howDidItGo).first)

        #expect(item.due == TestClock.date("2026-10-06 10:00"), "Sunday and Monday are off")
    }

    @Test("Aftercare late but in its 2 days: in Now, marked late")
    func aftercareLate() throws {
        let visit = makeQueueVisit(lia, at: "2026-09-29 09:00", status: .completed)
        let now = TestClock.date("2026-10-01 11:00")
        let queue = fixture([visit], now: now).make()
        let item = try #require(queue.now.first { $0.kind == .aftercare })

        #expect(item.isLate(now: now, calendar: calendar))
    }

    @Test("Past its 2 days, aftercare is left behind today, then gone")
    func aftercareExpires() {
        let visit = makeQueueVisit(lia, at: "2026-09-29 09:00", status: .completed)

        #expect(fixture([visit]).make().leftBehind.map(\.kind) == [.aftercare])
        #expect(fixture([visit], now: TestClock.date("2026-10-02 12:00")).items(.aftercare).isEmpty)
    }

    @Test("How did it go can be sent for 3 days")
    func checkInWindow() {
        let visit = makeQueueVisit(lia, at: "2026-09-28 09:00", status: .completed)

        // Due Tuesday 29 at 10:00, sendable until Friday 2 at 10:00.
        #expect(fixture([visit], now: TestClock.date("2026-10-02 09:00")).make().now.map(\.kind) == [.howDidItGo])
        #expect(fixture([visit], now: TestClock.date("2026-10-02 10:00")).make().leftBehind.map(\.kind)
            == [.howDidItGo])
    }

    @Test("A client who asked for no messages gets no aftercare")
    func clientOptedOut() {
        let quiet = makeQueueClient(name: "Rita Faria", remindersEnabled: false)
        let setup = SendQueueFixture(
            appointments: [makeQueueVisit(quiet, at: "2026-10-01 09:00", status: .completed)], clients: [quiet]
        )

        #expect(setup.make().isEmpty)
    }

    // MARK: - Missed and cancelled

    @Test("A missed visit: the offer to rebook is due 1 hour after its start, for 3 days")
    func noShow() throws {
        let visit = makeQueueVisit(lia, at: "2026-10-01 09:00", status: .noShow)
        let item = try #require(fixture([visit]).make().now.first)

        #expect(item.kind == .noShow)
        #expect(item.due == TestClock.date("2026-10-01 10:00"))
        #expect(item.expires == TestClock.date("2026-10-04 10:00"))
        #expect(fixture([visit], now: TestClock.date("2026-10-04 12:00")).make().leftBehind.map(\.kind) == [.noShow])
    }

    @Test("A visit the client cancelled: the offer is due the next day at 10:00")
    func cancelledByClient() throws {
        let visit = makeQueueVisit(
            lia, at: "2026-10-03 14:00", status: .cancelled, cancelledAt: TestClock.date("2026-09-30 15:00"),
            cancelledBy: .client
        )
        let item = try #require(fixture([visit]).make().now.first)

        #expect(item.kind == .cancelled)
        #expect(item.due == TestClock.date("2026-10-01 10:00"))
        #expect(item.expires == TestClock.date("2026-10-04 10:00"))
    }

    @Test("A visit she cancelled herself gets no offer")
    func cancelledByHer() {
        let visit = makeQueueVisit(
            lia, at: "2026-10-03 14:00", status: .cancelled, cancelledAt: TestClock.date("2026-09-30 15:00"),
            cancelledBy: .professional
        )

        #expect(fixture([visit]).make().isEmpty)
    }

    @Test("Booked again: the offer to rebook leaves")
    func bookedAgain() {
        let missed = makeQueueVisit(lia, at: "2026-10-01 09:00", status: .noShow)
        let again = makeQueueVisit(lia, at: "2026-10-20 09:00", bookedAt: TestClock.date("2026-10-01 11:00"))

        #expect(fixture([missed, again]).items(.noShow).isEmpty)
    }
}
