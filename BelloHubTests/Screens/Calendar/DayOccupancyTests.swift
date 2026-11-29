//
//  DayOccupancyTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("DayOccupancy")
struct DayOccupancyTests {
    private let days = CalendarDays(timeZone: TestClock.saoPaulo, firstWeekday: 2)

    @Test("The dots follow the share of the day that is booked, never the number of clients",
          arguments: [
            (0, 10, DayOccupancy.empty), (1, 10, .low), (3, 10, .low), (4, 10, .half), (7, 10, .half),
            (8, 10, .full), (10, 10, .full), (2, 2, .full), (1, 3, .low), (12, 30, .half), (24, 30, .full)
          ])
    func levels(booked: Int, capacity: Int, expected: DayOccupancy) {
        #expect(DayOccupancy.level(booked: booked, capacity: capacity) == expected)
    }

    @Test("Up to three dots, and none for an empty day")
    func dots() {
        #expect(DayOccupancy.allCases.map(\.dots) == [0, 1, 2, 3])
    }

    @Test("Only a day with no room left at all is fully booked; nearly full is not")
    func noRoom() {
        #expect(DayOccupancy.hasNoRoom(booked: 3, capacity: 3))
        #expect(!DayOccupancy.hasNoRoom(booked: 8, capacity: 10))
        #expect(!DayOccupancy.hasNoRoom(booked: 0, capacity: 0))
    }

    private func readings(now: Date, appointments: [Appointment]) -> [Date: DayOccupancy.Reading] {
        DayOccupancy.readings(
            weekOf: TestClock.date("2026-10-01 00:00"),
            WeekSummary.Input(
                now: now, settings: makeAvailability(breaks: [], bufferMinutes: 0), appointments: appointments,
                blocks: [], shortestServiceMinutes: 60
            ),
            days: days
        )
    }

    @Test("Each working day of the week gets a reading; a day she does not work and has no visit gets none")
    func weekReadings() {
        let result = readings(now: TestClock.now, appointments: [makeVisit(start: friday("10:00"))])
        #expect(result[friday("00:00")] == DayOccupancy.Reading(level: .low, noRoom: false))
        #expect(result[TestClock.date("2026-09-29 00:00")]?.level == .empty)
        #expect(result[TestClock.date("2026-09-28 00:00")] == nil, "Monday is not a working day")
    }

    @Test("The dots measure the whole working day, so they do not fill up as the hours pass")
    func wholeDay() {
        let visits = [makeVisit(start: friday("10:00")), makeVisit(start: friday("11:00"))]
        let morning = readings(now: TestClock.date("2026-09-28 08:00"), appointments: visits)
        let evening = readings(now: friday("18:30"), appointments: visits)
        #expect(morning[friday("00:00")] == evening[friday("00:00")])
        #expect(evening[friday("00:00")]?.level == .low)
    }

    @Test("A day booked from opening to closing is full with no room left")
    func fullDay() {
        let result = readings(now: TestClock.now, appointments: [makeVisit(start: friday("09:00"), minutes: 600)])
        #expect(result[friday("00:00")] == DayOccupancy.Reading(level: .full, noRoom: true))
    }
}
