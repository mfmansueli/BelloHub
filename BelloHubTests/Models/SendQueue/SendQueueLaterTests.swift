//
//  SendQueueLaterTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// "Later" in the one-by-one sheet (D176): in 1 hour (out of the night), tonight at 19:00 while it is ahead, tomorrow
/// at 10:00.
@Suite("SendQueueLater")
struct SendQueueLaterTests {
    private let calendar = TestClock.calendar()

    @Test("At noon: in 1 hour, tonight and tomorrow")
    func noon() {
        let now = TestClock.now

        #expect(SendQueueLater.options(now: now, calendar: calendar) == [.inAnHour, .tonight, .tomorrow])
        #expect(SendQueueLater.inAnHour.until(now: now, calendar: calendar) == TestClock.date("2026-10-01 13:00"))
        #expect(SendQueueLater.tonight.until(now: now, calendar: calendar) == TestClock.date("2026-10-01 19:00"))
        #expect(SendQueueLater.tomorrow.until(now: now, calendar: calendar) == TestClock.date("2026-10-02 10:00"))
    }

    @Test("In the evening: no tonight, and in 1 hour never falls in the night")
    func evening() {
        let now = TestClock.date("2026-10-01 20:30")

        #expect(SendQueueLater.options(now: now, calendar: calendar) == [.inAnHour, .tomorrow])
        #expect(SendQueueLater.inAnHour.until(now: now, calendar: calendar) == TestClock.date("2026-10-02 08:00"))
    }
}
