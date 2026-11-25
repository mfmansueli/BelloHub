//
//  CheckInReminderTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// "Remind me tomorrow" after a reaction (RECORDS-TREATMENT-14): tomorrow morning, one per client, a generic text,
/// and a tap opens her record.
@Suite("CheckInReminder")
struct CheckInReminderTests {
    private let calendar = TestClock.calendar()
    private let texts = NotificationTexts.localized(in: Locale(identifier: "en"))

    @Test("Tomorrow at 10:00 in the business time zone, also late at night")
    func tomorrowMorning() {
        #expect(CheckInReminder.tomorrowMorning(after: TestClock.date("2026-10-01 15:00"), calendar: calendar)
            == TestClock.date("2026-10-02 10:00"))
        #expect(CheckInReminder.tomorrowMorning(after: TestClock.date("2026-10-01 23:50"), calendar: calendar)
            == TestClock.date("2026-10-02 10:00"))
    }

    @Test("One per client, the newest wins, and the ones already past are gone")
    func onePerClient() {
        let ana = UUID()
        let bia = UUID()
        let list = [
            CheckInReminder(clientID: ana, fireAt: TestClock.days(1)),
            CheckInReminder(clientID: bia, fireAt: TestClock.days(-1))
        ]
        let newer = CheckInReminder(clientID: ana, fireAt: TestClock.days(2))
        let added = CheckInReminder.adding(newer, to: list, now: TestClock.now)
        #expect(added == [CheckInReminder(clientID: ana, fireAt: TestClock.days(2))])
    }

    @Test("The planner rings it at its time with generic words, held by quiet hours, and a tap opens her record")
    func planned() throws {
        let ana = UUID()
        var prefs = NotificationPrefs.standard
        prefs.quietHours = QuietHoursWindow(fromMinutes: 22 * 60, untilMinutes: 7 * 60)
        let input = NotificationPlanner.Input(
            now: TestClock.now, calendar: calendar, appointments: [], clients: [], prefs: prefs,
            checkIns: [
                CheckInReminder(clientID: ana, fireAt: TestClock.date("2026-10-02 10:00")),
                CheckInReminder(clientID: UUID(), fireAt: TestClock.date("2026-10-02 23:00")),
                CheckInReminder(clientID: UUID(), fireAt: TestClock.days(-1))
            ]
        )
        let plan = NotificationPlanner.plan(input, texts: texts).filter { $0.kind == .checkInReminder }

        #expect(plan.count == 2, "the past one is dropped")
        let first = try #require(plan.first)
        #expect(first.fireDate == TestClock.date("2026-10-02 10:00"))
        #expect(plan.last?.fireDate == TestClock.date("2026-10-03 07:00"), "quiet hours hold it")
        #expect(first.title == "Time to check in")
        #expect(NotificationRoute(userInfo: first.userInfo) == .client(id: ana))
    }
}
