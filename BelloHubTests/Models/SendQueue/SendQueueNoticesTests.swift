//
//  SendQueueNoticesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The local notices of the send queue (D176): at most 2 a day, 3 hours apart at least, never on a day off, and
/// the second one counts only what came due after the first.
@Suite("SendQueueNotices")
struct SendQueueNoticesTests {
    private let lia = makeQueueClient()
    private let workdays = SendQueueWorkdays(
        availability: makeAvailability(), blocks: [], calendar: TestClock.calendar()
    )

    private func item(_ text: String, _ index: Int) -> SendQueueItem {
        SendQueueItem(kind: .aftercare, client: lia, occurrence: "item\(index)", due: TestClock.date(text))
    }

    @Test("The first notice comes with the day's first message and counts what waits already")
    func firstNotice() {
        var queue = SendQueue()
        queue.now = [item("2026-10-01 10:00", 0)]
        queue.laterToday = [item("2026-10-01 14:00", 1), item("2026-10-01 15:00", 2), item("2026-10-01 18:00", 3)]
        let notices = SendQueueNotices.plan(queue, now: TestClock.now, workdays: workdays)

        #expect(notices == [
            SendQueueNotices.Notice(fireAt: TestClock.date("2026-10-01 14:00"), count: 2),
            SendQueueNotices.Notice(fireAt: TestClock.date("2026-10-01 18:00"), count: 2)
        ])
    }

    @Test("At most 2 a day")
    func atMostTwo() {
        var queue = SendQueue()
        queue.laterToday = (0..<6).map { item("2026-10-01 \(13 + $0 * 1):00", $0) }
        let notices = SendQueueNotices.plan(queue, now: TestClock.now, workdays: workdays)

        #expect(notices.count == 2)
    }

    @Test("Never on a day off")
    func dayOff() {
        var queue = SendQueue()
        queue.upcoming = [item("2026-10-04 10:00", 0), item("2026-10-06 10:00", 1)]
        let notices = SendQueueNotices.plan(queue, now: TestClock.now, workdays: workdays)

        #expect(notices.map(\.fireAt) == [TestClock.date("2026-10-06 10:00")])
    }

    @Test("Nothing ahead, no notice")
    func nothingAhead() {
        var queue = SendQueue()
        queue.now = [item("2026-10-01 10:00", 0)]

        #expect(SendQueueNotices.plan(queue, now: TestClock.now, workdays: workdays).isEmpty)
    }
}
