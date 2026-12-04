//
//  SendQueueDecisionTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Her decisions and the chats she opened (D176): two messages to one client on one day become one, Later moves a
/// message, Don't send removes it, an opened chat is done for today, "I didn't send it" brings it back, and "Send
/// anyway" keeps one that passed its time.
@Suite("SendQueuePlanner decisions")
struct SendQueueDecisionTests {
    private let lia: Client
    /// A visit this morning: its aftercare is due at 12:00, so it waits in Now at 13:00.
    private let aftercareFixture: SendQueueFixture
    private let aftercareID: String

    init() {
        let lia = makeQueueClient()
        let visit = makeQueueVisit(lia, at: "2026-10-01 09:00", status: .completed)
        self.lia = lia
        aftercareFixture = SendQueueFixture(
            now: TestClock.date("2026-10-01 13:00"), appointments: [visit], clients: [lia]
        )
        aftercareID = "aftercare:\(visit.id.uuidString)"
    }

    @Test("Two messages for one client on one day are one, with the most urgent kind first")
    func merged() throws {
        let ana = makeQueueClient(name: "Ana Reis", birthday: Birthday(month: 10, day: 2))
        let setup = SendQueueFixture(appointments: [makeQueueVisit(ana, at: "2026-10-03 14:00")], clients: [ana])
        let queue = setup.make()
        let item = try #require(queue.upcoming.first)

        #expect(queue.upcoming.count == 1)
        #expect(item.kind == .reminder)
        #expect(item.mergedKinds == [.birthday])
        #expect(item.occurrences.count == 2)
        #expect(item.due == TestClock.date("2026-10-02 09:00"), "the earlier time of the two")
    }

    @Test("Later moves the message to its new time")
    func snoozed() throws {
        var setup = aftercareFixture
        setup.decisions = [aftercareID: SendQueueDecision(snoozedUntil: TestClock.date("2026-10-01 15:00"))]
        let item = try #require(setup.make().laterToday.first)

        #expect(item.due == TestClock.date("2026-10-01 15:00"))
    }

    @Test("Don't send removes it")
    func dismissed() {
        var setup = aftercareFixture
        setup.decisions = [aftercareID: SendQueueDecision(dismissedAt: TestClock.date("2026-10-01 12:30"))]

        #expect(setup.items(.aftercare).isEmpty)
    }

    @Test("Never send this to this client removes the kind for her")
    func optedOut() {
        var setup = aftercareFixture
        setup.optOuts = [SendQueuePlanner.optOutKey(clientID: lia.id, kind: .aftercare)]

        #expect(setup.items(.aftercare).isEmpty)
        #expect(setup.items(.howDidItGo).count == 1)
    }

    @Test("A kind she switched off is not suggested")
    func kindOff() {
        var setup = aftercareFixture
        setup.prefs.sendQueue.off = [.aftercare]

        #expect(setup.items(.aftercare).isEmpty)
    }

    @Test("A chat opened today is done for today; one opened from the client's record counts too")
    func opened() throws {
        var setup = aftercareFixture
        setup.messageLogs = [MessageLog(
            id: UUID(), clientID: lia.id, channel: .whatsapp, template: BuiltInQuickReply.aftercare.rawValue,
            openedAt: TestClock.date("2026-10-01 12:30")
        )]
        let item = try #require(setup.make().doneToday.first)

        #expect(item.kind == .aftercare)
        #expect(item.openedAt == TestClock.date("2026-10-01 12:30"))
        #expect(setup.make().now.isEmpty)
    }

    @Test("I didn't send it brings the message back")
    func notSent() {
        var setup = aftercareFixture
        setup.decisions = [aftercareID: SendQueueDecision(
            openedAt: TestClock.date("2026-10-01 12:30"), notSentAt: TestClock.date("2026-10-01 12:40")
        )]

        #expect(setup.make().now.map(\.kind) == [.aftercare])
    }

    @Test("What was opened on another day is not listed at all")
    func openedBefore() {
        var setup = aftercareFixture
        setup.now = TestClock.date("2026-10-02 09:00")
        setup.decisions = [aftercareID: SendQueueDecision(openedAt: TestClock.date("2026-10-01 12:30"))]

        #expect(setup.items(.aftercare).isEmpty)
    }

    @Test("Send anyway keeps a message that passed its time sendable today")
    func kept() {
        var setup = SendQueueFixture(
            appointments: [makeQueueVisit(lia, at: "2026-09-29 09:00", status: .completed)], clients: [lia]
        )
        let id = "aftercare:\(setup.appointments[0].id.uuidString)"
        #expect(setup.make().leftBehind.map(\.id) == [id])

        setup.decisions = [id: SendQueueDecision(keptAt: TestClock.date("2026-10-01 12:00"))]

        #expect(setup.make().now.map(\.id).contains(id))
        #expect(setup.make().leftBehind.isEmpty)
    }

    @Test("Now, later today and the next days are each in order of time")
    func order() {
        let ana = makeQueueClient(name: "Ana Reis")
        let setup = SendQueueFixture(
            appointments: [
                makeQueueVisit(lia, at: "2026-10-02 14:00"),
                makeQueueVisit(ana, at: "2026-10-01 09:00", status: .noShow)
            ],
            clients: [lia, ana]
        )
        let queue = setup.make()

        #expect(queue.now.map(\.kind) == [.noShow])
        #expect(queue.laterToday.map(\.kind) == [.reminder])
        #expect(queue.next?.due == TestClock.date("2026-10-01 18:00"))
    }
}
