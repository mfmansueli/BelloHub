//
//  SendQueueReminderTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The reminder of a visit in the send queue (D176): the evening before at her hour, moved off days off, never at
/// night, sendable until 2 hours before the visit.
@Suite("SendQueuePlanner reminders")
struct SendQueueReminderTests {
    private let lia = makeQueueClient()

    private func fixture(_ visits: [Appointment], now: Date = TestClock.now) -> SendQueueFixture {
        SendQueueFixture(now: now, appointments: visits, clients: [lia])
    }

    @Test("A reminder is due the evening before the visit, at her reminder hour")
    func eveningBefore() throws {
        let visit = makeQueueVisit(lia, at: "2026-10-02 14:00")
        let queue = fixture([visit]).make()
        let item = try #require(queue.laterToday.first)

        #expect(item.kind == .reminder)
        #expect(item.due == TestClock.date("2026-10-01 18:00"))
        #expect(item.expires == TestClock.date("2026-10-02 12:00"), "it can be sent until 2 hours before the visit")
        #expect(queue.now.isEmpty)
    }

    @Test("Once her hour has passed, the reminder is in Now")
    func dueNow() {
        let visit = makeQueueVisit(lia, at: "2026-10-02 14:00")
        let queue = fixture([visit], now: TestClock.date("2026-10-01 19:00")).make()

        #expect(queue.now.map(\.kind) == [.reminder])
    }

    @Test("Her reminder hour moves the moment")
    func ownHour() throws {
        var setup = fixture([makeQueueVisit(lia, at: "2026-10-02 14:00")])
        setup.prefs.reminderTimeMinutes = 17 * 60 + 30
        let item = try #require(setup.items(.reminder).first)

        #expect(item.due == TestClock.date("2026-10-01 17:30"))
    }

    @Test("When the evening before is a day off, the reminder moves to the last working day before it")
    func dayOffBefore() throws {
        // Tuesday's visit: Monday and Sunday are off, so Saturday evening.
        let visit = makeQueueVisit(lia, at: "2026-10-06 10:00")
        let queue = fixture([visit]).make()
        let item = try #require(queue.upcoming.first)

        #expect(item.due == TestClock.date("2026-10-03 18:00"))
    }

    @Test("A blocked day (vacation) counts as a day off")
    func blockedDay() throws {
        var setup = fixture([makeQueueVisit(lia, at: "2026-10-03 14:00")])
        setup.blocks = [TimeBlock(
            id: UUID(), startsAt: TestClock.date("2026-10-02 00:00"), endsAt: TestClock.date("2026-10-03 00:00")
        )]
        let item = try #require(setup.items(.reminder).first)

        #expect(item.due == TestClock.date("2026-10-01 18:00"))
    }

    @Test("Booked after her reminder hour: the reminder is due at once")
    func lateBooking() throws {
        let visit = makeQueueVisit(lia, at: "2026-10-02 14:00", bookedAt: TestClock.date("2026-10-01 19:30"))
        let queue = fixture([visit], now: TestClock.date("2026-10-01 20:00")).make()
        let item = try #require(queue.now.first)

        #expect(item.due == TestClock.date("2026-10-01 19:30"))
    }

    @Test("Booked late at night: the reminder waits until 8:00")
    func bookedAtNight() throws {
        let visit = makeQueueVisit(lia, at: "2026-10-02 14:00", bookedAt: TestClock.date("2026-10-01 22:00"))
        let queue = fixture([visit], now: TestClock.date("2026-10-01 22:30")).make()
        let item = try #require(queue.upcoming.first)

        #expect(item.due == TestClock.date("2026-10-02 08:00"))
        #expect(queue.now.isEmpty)
    }

    @Test("A visit less than 3 hours after it was booked gets no reminder")
    func shortLead() {
        let soon = makeQueueVisit(lia, at: "2026-10-01 14:00", bookedAt: TestClock.date("2026-10-01 11:30"))
        let later = makeQueueVisit(lia, at: "2026-10-01 16:00", bookedAt: TestClock.date("2026-10-01 12:00"))

        #expect(fixture([soon]).items(.reminder).isEmpty)
        #expect(fixture([later]).make().now.map(\.kind) == [.reminder])
    }

    @Test("A rescheduled visit: the reminder follows the new time, even after the old one was opened")
    func rescheduled() throws {
        var visit = makeQueueVisit(lia, at: "2026-10-02 14:00")
        let old = "reminder:\(visit.id.uuidString):\(Int(visit.startsAt.timeIntervalSince1970))"
        visit.startsAt = TestClock.date("2026-10-03 14:00")
        visit.endsAt = TestClock.date("2026-10-03 15:00")
        var setup = fixture([visit])
        setup.decisions = [old: SendQueueDecision(openedAt: TestClock.date("2026-09-30 18:10"))]
        let item = try #require(setup.make().upcoming.first)

        #expect(item.kind == .reminder)
        #expect(item.due == TestClock.date("2026-10-02 18:00"))
        #expect(setup.make().doneToday.isEmpty)
    }

    @Test("A cancelled visit has no reminder")
    func cancelled() {
        let visit = makeQueueVisit(
            lia, at: "2026-10-02 14:00", status: .cancelled, cancelledAt: TestClock.date("2026-10-01 09:00"),
            cancelledBy: .professional
        )

        #expect(fixture([visit]).make().isEmpty)
    }

    @Test("Late but in time: still in Now, marked late, until 2 hours before the visit")
    func lateInWindow() throws {
        let visit = makeQueueVisit(lia, at: "2026-10-02 16:00")
        let now = TestClock.date("2026-10-02 11:00")
        let queue = fixture([visit], now: now).make()
        let item = try #require(queue.now.first)

        #expect(item.kind == .reminder)
        #expect(item.isLate(now: now, calendar: TestClock.calendar()))
    }

    @Test("Past the window, the reminder leaves the queue and is left behind today")
    func pastWindow() {
        let visit = makeQueueVisit(lia, at: "2026-10-02 14:00")
        let queue = fixture([visit], now: TestClock.date("2026-10-02 12:30")).make()

        #expect(queue.now.isEmpty)
        #expect(queue.leftBehind.map(\.kind) == [.reminder])
    }

    @Test("The appointment says \"Reminder not sent\" from 2 hours before the visit until it starts")
    func missed() {
        let visit = makeQueueVisit(lia, at: "2026-10-02 14:00")
        let calendar = TestClock.calendar()
        let missed = { (text: String) in
            SendQueuePlanner.reminderMissed(
                visit, client: lia, prefs: .standard, now: TestClock.date(text), calendar: calendar
            )
        }

        #expect(!missed("2026-10-02 11:59"))
        #expect(missed("2026-10-02 12:00"))
        #expect(missed("2026-10-02 13:59"))
        #expect(!missed("2026-10-02 14:00"))
        #expect(AppointmentReminder.make(
            for: visit, client: lia, now: TestClock.date("2026-10-02 12:30"), calendar: calendar
        ) == .missed)
    }

    @Test("A reminder whose chat was opened today is in Done today")
    func openedToday() throws {
        var visit = makeQueueVisit(lia, at: "2026-10-02 14:00")
        visit.reminderSentAt = TestClock.date("2026-10-01 18:30")
        let queue = fixture([visit], now: TestClock.date("2026-10-01 19:00")).make()
        let item = try #require(queue.doneToday.first)

        #expect(item.openedAt == TestClock.date("2026-10-01 18:30"))
        #expect(queue.now.isEmpty)
        #expect(SendQueuePlanner.reminderMissed(
            visit, client: lia, prefs: .standard, now: TestClock.date("2026-10-02 13:00"),
            calendar: TestClock.calendar()
        ) == false)
    }

    @Test("With client reminders off there is no reminder")
    func switchedOff() {
        var setup = fixture([makeQueueVisit(lia, at: "2026-10-02 14:00")])
        setup.prefs.clientRemindersEnabled = false

        #expect(setup.items(.reminder).isEmpty)
    }

    @Test("A client with no phone is listed, but skipped by one by one")
    func noPhone() throws {
        let nina = makeQueueClient(name: "Nina Prado", phone: nil)
        let setup = SendQueueFixture(
            now: TestClock.date("2026-10-01 19:00"),
            appointments: [makeQueueVisit(nina, at: "2026-10-02 14:00")], clients: [nina]
        )
        let queue = setup.make()
        let item = try #require(queue.now.first)

        #expect(!item.hasPhone)
        #expect(queue.oneByOne.isEmpty)
    }
}
