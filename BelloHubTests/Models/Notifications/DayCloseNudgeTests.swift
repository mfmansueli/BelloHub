//
//  DayCloseNudgeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("DayCloseNudge")
struct DayCloseNudgeTests {
    private let calendar = TestClock.calendar()

    private func visit(_ start: String, minutes: Double = 60, status: AppointmentStatus = .booked) -> Appointment {
        let starts = TestClock.date(start)
        return Appointment(
            clientID: UUID(), serviceName: "Facial", startsAt: starts, endsAt: starts.addingTimeInterval(minutes * 60),
            totalMinutes: Int(minutes), status: status, createdAt: TestClock.days(-3)
        )
    }

    @Test("A visit she never marked counts on its own evening, with the records owed (JOURNEY-04)")
    func countsOpenVisits() throws {
        let visits = [
            visit("2026-10-01 09:00"), visit("2026-10-01 11:00", status: .completed),
            visit("2026-10-01 14:00", status: .cancelled), visit("2026-10-01 16:00", status: .confirmed),
            visit("2026-10-02 10:00")
        ]
        let plan = try #require(DayCloseNudge.plan(
            visits: visits, recordsOwed: 1, now: TestClock.date("2026-10-01 08:00"), calendar: calendar
        ))
        #expect(plan.visitsToClose == 2)
        #expect(plan.total == 3)
        #expect(plan.fireAt == TestClock.date("2026-10-01 19:00"))
    }

    @Test("It comes 30 minutes after a visit that ends late, never before 19:00")
    func afterTheLastVisit() throws {
        let late = try #require(DayCloseNudge.plan(
            visits: [visit("2026-10-01 19:30", minutes: 90)], recordsOwed: 0,
            now: TestClock.date("2026-10-01 08:00"), calendar: calendar
        ))
        #expect(late.fireAt == TestClock.date("2026-10-01 21:30"))
    }

    @Test("Once today's has passed, an open visit of today does not ring again: tomorrow's evening counts tomorrow")
    func ringsOnce() throws {
        let visits = [visit("2026-10-01 09:00"), visit("2026-10-02 10:00")]
        let tomorrow = try #require(DayCloseNudge.plan(
            visits: visits, recordsOwed: 0, now: TestClock.date("2026-10-01 20:00"), calendar: calendar
        ))
        #expect(tomorrow.visitsToClose == 1)
        #expect(tomorrow.fireAt == TestClock.date("2026-10-02 19:00"))
        #expect(DayCloseNudge.plan(
            visits: [visit("2026-10-01 09:00")], recordsOwed: 0, now: TestClock.date("2026-10-01 20:00"),
            calendar: calendar
        ) == nil)
    }

    @Test("Nothing open and nothing owed says nothing")
    func nothing() {
        #expect(DayCloseNudge.plan(
            visits: [visit("2026-10-01 09:00", status: .completed)], recordsOwed: 0,
            now: TestClock.date("2026-10-01 08:00"), calendar: calendar
        ) == nil)
    }
}
