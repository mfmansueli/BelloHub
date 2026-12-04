//
//  SendQueueWorkdaysTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Which days count for the send queue (D176): her weekly hours, minus days fully blocked (vacation).
@Suite("SendQueueWorkdays")
struct SendQueueWorkdaysTests {
    private let calendar = TestClock.calendar()

    @Test("Her weekly days are working days; Sunday and Monday are not")
    func weekly() {
        let workdays = SendQueueWorkdays(availability: makeAvailability(), blocks: [], calendar: calendar)

        #expect(workdays.isWorking(TestClock.date("2026-10-01 12:00")))
        #expect(!workdays.isWorking(TestClock.date("2026-10-04 12:00")))
        #expect(!workdays.isWorking(TestClock.date("2026-10-05 12:00")))
        #expect(workdays.lastWorking(onOrBefore: TestClock.date("2026-10-05 18:00"))
            == TestClock.date("2026-10-03 00:00"))
        #expect(workdays.firstWorking(onOrAfter: TestClock.date("2026-10-04 10:00"))
            == TestClock.date("2026-10-06 00:00"))
    }

    @Test("A block over the whole working day makes it a day off; a short one does not")
    func blocks() {
        let vacation = TimeBlock(
            id: UUID(), startsAt: TestClock.date("2026-10-02 00:00"), endsAt: TestClock.date("2026-10-03 00:00")
        )
        let dentist = TimeBlock(
            id: UUID(), startsAt: TestClock.date("2026-10-01 10:00"), endsAt: TestClock.date("2026-10-01 11:00")
        )
        let workdays = SendQueueWorkdays(
            availability: makeAvailability(), blocks: [vacation, dentist], calendar: calendar
        )

        #expect(!workdays.isWorking(TestClock.date("2026-10-02 12:00")))
        #expect(workdays.isWorking(TestClock.date("2026-10-01 12:00")))
    }

    @Test("With no weekly hours set, every day counts")
    func noHours() {
        let workdays = SendQueueWorkdays.always(calendar: calendar)

        #expect(workdays.isWorking(TestClock.date("2026-10-04 12:00")))
    }
}
