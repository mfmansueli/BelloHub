//
//  RecoveryKeyReminderTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("RecoveryKeyReminder")
struct RecoveryKeyReminderTests {
    private let now = TestClock.now

    @Test("It shows from the first client until the words are saved")
    func showsUntilSaved() {
        #expect(!RecoveryKeyReminder.shows(status: .notSaved, snoozedUntil: nil, clientCount: 0, now: now))
        #expect(RecoveryKeyReminder.shows(status: .notSaved, snoozedUntil: nil, clientCount: 1, now: now))
        #expect(!RecoveryKeyReminder.shows(status: .saved(on: now), snoozedUntil: nil, clientCount: 5, now: now))
    }

    @Test("Later hides it for a week, then it comes back")
    func snooze() {
        let until = RecoveryKeyReminder.snoozed(from: now, calendar: TestClock.calendar())
        func shows(afterDays days: Int) -> Bool {
            RecoveryKeyReminder.shows(status: .notSaved, snoozedUntil: until, clientCount: 1, now: TestClock.days(days))
        }
        #expect(!shows(afterDays: 6))
        #expect(shows(afterDays: 7))
    }
}
