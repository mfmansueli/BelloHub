//
//  AlertsBadgeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AlertsBadge")
struct AlertsBadgeTests {
    private let calendar = TestClock.calendar()

    private func visit(client: Client, daysAgo: Int, status: AppointmentStatus) -> Appointment {
        let starts = TestClock.days(-daysAgo)
        return Appointment(
            clientID: client.id, serviceName: "Facial", startsAt: starts, endsAt: starts.addingTimeInterval(3_600),
            totalMinutes: 60, status: status, createdAt: starts.addingTimeInterval(-86_400)
        )
    }

    @Test("Visits to close and records owed count in the badge, also a visit left open for weeks (JOURNEY-04)")
    func dayItems() {
        let ana = Client(id: UUID(), name: "Ana Costa", phoneE164: "+5511955550001", createdAt: TestClock.days(-200))
        let visits = [
            visit(client: ana, daysAgo: 40, status: .booked),
            visit(client: ana, daysAgo: 2, status: .confirmed),
            visit(client: ana, daysAgo: 1, status: .completed),
            visit(client: ana, daysAgo: 3, status: .cancelled)
        ]

        let items = AlertsBadge.dayItems(
            appointments: visits, marks: [], clients: [ana], now: TestClock.now, calendar: calendar
        )

        #expect(items == 3, "two visits to close, one record owed; a cancelled visit is closed")
        #expect(AlertsBadge.count(
            snapshot: InboxSnapshot(), refusedMoves: 0, conflicts: 0, dayItems: items, now: TestClock.now
        ) == 3)
    }
}
