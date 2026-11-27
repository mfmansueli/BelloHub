//
//  AvailabilityConflictsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// SET-06: the booked visits a change to her hours leaves outside them.
@Suite("AvailabilityConflicts")
struct AvailabilityConflictsTests {
    private let week = makeAvailability()
    private let client = UUID()

    /// Tuesday Oct 6, `hour`:00 in São Paulo, for an hour.
    private func visit(
        _ day: String = "2026-10-06", hour: Int = 11, status: AppointmentStatus = .booked
    ) -> Appointment {
        let start = TestClock.date("\(day) \(String(format: "%02d", hour)):00")
        return Appointment(
            clientID: client, serviceName: "Glow Facial", startsAt: start, endsAt: start.addingTimeInterval(3600),
            status: status, createdAt: TestClock.now
        )
    }

    @Test("Closing the weekday or shortening it below a visit leaves that visit out")
    func closingAndShortening() {
        let tuesday = visit()
        var closed = week
        closed.weekly.removeAll { $0.weekday == 3 }
        #expect(AvailabilityConflicts.leftOut([tuesday], old: week, new: closed, now: TestClock.now) == [tuesday])

        var shorter = week
        shorter.weekly = shorter.weekly.map {
            $0.weekday == 3 ? AvailabilityRule(weekday: 3, startMinutes: 540, endMinutes: 660) : $0
        }
        #expect(AvailabilityConflicts.leftOut([tuesday], old: week, new: shorter, now: TestClock.now) == [tuesday],
                "ends at 12:00, the day now ends at 11:00")
        let early = visit(hour: 9)
        #expect(AvailabilityConflicts.leftOut([early], old: week, new: shorter, now: TestClock.now).isEmpty)
    }

    @Test("A day off over a visit leaves it out")
    func dayOff() {
        let tuesday = visit()
        let off = DayOff(
            id: UUID(), startDate: TestClock.date("2026-10-06 00:00"), endDate: TestClock.date("2026-10-07 00:00"),
            kind: .vacation
        )
        let withOff = makeAvailability(daysOff: [off])
        #expect(AvailabilityConflicts.leftOut([tuesday], old: week, new: withOff, now: TestClock.now) == [tuesday])
    }

    @Test("A new break over a visit leaves it out; one beside it does not (FT-09)")
    func breakOverAVisit() {
        let tuesday = visit()
        var over = week
        over.breaks.append(BreakRule(weekday: 3, startMinutes: 690, endMinutes: 720, label: "Errand"))
        #expect(AvailabilityConflicts.leftOut([tuesday], old: week, new: over, now: TestClock.now) == [tuesday])

        var beside = week
        beside.breaks.append(BreakRule(weekday: 3, startMinutes: 720, endMinutes: 750, label: "Errand"))
        #expect(AvailabilityConflicts.leftOut([tuesday], old: week, new: beside, now: TestClock.now).isEmpty,
                "the visit ends at 12:00, the break starts then")
    }

    @Test("Visits already outside her hours, cancelled, done or past are never brought up")
    func onlyVisitsThatFitted() {
        var closed = week
        closed.weekly.removeAll { $0.weekday == 3 }
        let evening = visit(hour: 20)
        let cancelled = visit(status: .cancelled)
        let monday = visit("2026-10-05")
        let past = visit("2026-09-29")
        let visits = [evening, cancelled, monday, past]
        #expect(AvailabilityConflicts.leftOut(visits, old: week, new: closed, now: TestClock.now).isEmpty)
    }

    @Test("The visits come in time order")
    func order() {
        var closed = week
        closed.weekly.removeAll { $0.weekday == 3 || $0.weekday == 4 }
        let wednesday = visit("2026-10-07")
        let tuesday = visit()
        #expect(AvailabilityConflicts.leftOut([wednesday, tuesday], old: week, new: closed, now: TestClock.now)
            == [tuesday, wednesday])
    }
}
