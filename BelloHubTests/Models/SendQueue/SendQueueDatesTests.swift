//
//  SendQueueDatesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The messages tied to dates, not visits (D176): returns and plan sessions 3 days early, clients not back, reaction
/// follow-ups and birthdays. Returns, not back and reactions never expire; a belated birthday has 2 days.
@Suite("SendQueuePlanner dates")
struct SendQueueDatesTests {
    private let lia = makeQueueClient()
    private let calendar = TestClock.calendar()
    private let facial = makeService(name: "Glow Facial", followUpWeeks: 4)
    private let peel = makeService(name: "Peel", followUpWeeks: nil)

    private func fixture(lastVisit: String, service: Service, now: Date = TestClock.now) -> SendQueueFixture {
        SendQueueFixture(
            now: now,
            appointments: [makeQueueVisit(lia, at: lastVisit, status: .completed, serviceID: service.id)],
            clients: [lia], services: [facial, peel]
        )
    }

    // MARK: - Returns and not back

    @Test("A return is due 3 days before its date, at 10:00")
    func returnLead() throws {
        // Last visit Sunday Sep 6 + 4 weeks = Sunday Oct 4; 3 days before is today.
        let item = try #require(fixture(lastVisit: "2026-09-06 11:00", service: facial).make().now.first)

        #expect(item.kind == .returnDue)
        #expect(item.due == TestClock.date("2026-10-01 10:00"))
        #expect(item.expires == nil, "a return never expires")
    }

    @Test("A return further away waits in the next days")
    func returnAhead() throws {
        let item = try #require(fixture(lastVisit: "2026-09-07 11:00", service: facial).make().upcoming.first)

        #expect(item.due == TestClock.date("2026-10-02 10:00"))
    }

    @Test("A return never expires: it says how long it has been waiting")
    func returnWaits() throws {
        // Due Monday Sep 21, a day off, so Tuesday Sep 22 at 10:00.
        let item = try #require(fixture(lastVisit: "2026-08-27 11:00", service: facial).make().now.first)

        #expect(item.kind == .returnDue)
        #expect(item.due == TestClock.date("2026-09-22 10:00"))
        #expect(item.waitingDays(now: TestClock.now, calendar: calendar) == 9)
        #expect(!item.isLate(now: TestClock.now, calendar: calendar), "waiting is not late")
    }

    @Test("A return waiting 2 weeks becomes not back")
    func returnBecomesNotBack() throws {
        let queue = fixture(lastVisit: "2026-08-17 11:00", service: facial).make()

        #expect(queue.all.map(\.kind) == [.notBack])
    }

    @Test("Not back: due when her usual interval has passed, at 10:00, on a working day")
    func notBack() throws {
        // Jul 23 + 60 days = Monday Sep 21, a day off, so Tuesday.
        let item = try #require(fixture(lastVisit: "2026-07-23 11:00", service: peel).make().now.first)

        #expect(item.kind == .notBack)
        #expect(item.due == TestClock.date("2026-09-22 10:00"))
        #expect(item.occurrence.hasPrefix("notBack:"))
    }

    @Test("Not back replaces the return of the same client")
    func notBackReplacesReturn() {
        let queue = fixture(lastVisit: "2026-07-23 11:00", service: facial).make()

        #expect(queue.all.count == 1)
        #expect(queue.all.first?.occurrence.hasPrefix("notBack:") == true)
    }

    @Test("Booked again: the return and not back leave")
    func bookedAgain() {
        var setup = fixture(lastVisit: "2026-07-23 11:00", service: facial)
        setup.appointments.append(makeQueueVisit(lia, at: "2026-10-20 10:00"))

        #expect(setup.make().all.filter { $0.kind == .returnDue || $0.kind == .notBack }.isEmpty)
    }

    // MARK: - Reactions

    @Test("A reaction follow-up is due on the day she set, at 10:00, and never expires")
    func reaction() throws {
        var setup = SendQueueFixture(clients: [lia])
        setup.reactionNotes = [IncidentFollowUpMark(
            id: UUID(), clientID: lia.id, occurredAt: TestClock.date("2026-10-01 09:00"), needsFollowUp: true
        )]
        let item = try #require(setup.make().now.first)

        #expect(item.kind == .reactionFollowUp)
        #expect(item.due == TestClock.date("2026-10-01 10:00"))
        #expect(item.expires == nil)
    }

    @Test("A reaction follow-up on a day off waits until she is back; one already handled is not listed")
    func reactionDayOff() throws {
        var setup = SendQueueFixture(now: TestClock.date("2026-10-04 12:00"), clients: [lia])
        setup.reactionNotes = [
            IncidentFollowUpMark(
                id: UUID(), clientID: lia.id, occurredAt: TestClock.date("2026-10-04 09:00"), needsFollowUp: true
            ),
            IncidentFollowUpMark(
                id: UUID(), clientID: lia.id, occurredAt: TestClock.date("2026-10-04 09:00"), needsFollowUp: false
            )
        ]
        let queue = setup.make()

        #expect(queue.all.count == 1)
        #expect(queue.upcoming.first?.due == TestClock.date("2026-10-06 10:00"))
    }

    // MARK: - Birthdays

    @Test("A birthday is due on the day at 9:00")
    func birthday() throws {
        let ana = makeQueueClient(name: "Ana Reis", birthday: Birthday(month: 10, day: 1))
        let item = try #require(SendQueueFixture(clients: [ana]).make().now.first)

        #expect(item.kind == .birthday)
        #expect(item.due == TestClock.date("2026-10-01 09:00"))
        #expect(!item.isBelated(now: TestClock.now, calendar: calendar))
    }

    @Test("A birthday on a day off moves to her next working day")
    func birthdayDayOff() throws {
        let ana = makeQueueClient(name: "Ana Reis", birthday: Birthday(month: 10, day: 4))
        let item = try #require(SendQueueFixture(clients: [ana]).make().upcoming.first)

        #expect(item.due == TestClock.date("2026-10-06 09:00"))
    }

    @Test("A missed birthday can still be sent for 2 days, with a belated text")
    func belatedBirthday() throws {
        let ana = makeQueueClient(name: "Ana Reis", birthday: Birthday(month: 9, day: 30))
        let lastMoment = TestClock.date("2026-10-02 20:00")
        let item = try #require(SendQueueFixture(now: lastMoment, clients: [ana]).make().now.first)

        #expect(item.isBelated(now: lastMoment, calendar: calendar))
        #expect(item.isLate(now: lastMoment, calendar: calendar))
        #expect(item.expires == TestClock.date("2026-10-03 00:00"))
        #expect(SendQueueFixture(now: TestClock.date("2026-10-03 09:00"), clients: [ana]).make().now.isEmpty)
    }

    @Test("A birthday more than a week away is not listed yet")
    func birthdayFarAway() {
        let ana = makeQueueClient(name: "Ana Reis", birthday: Birthday(month: 10, day: 12))

        #expect(SendQueueFixture(clients: [ana]).make().isEmpty)
    }
}
