//
//  BookingImporterReminderTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// JOURNEY-18: a reminder she sent names a time; when the server moves the visit, it no longer counts.
@Suite("BookingImporter reminders")
struct BookingImporterReminderTests {
    private func mirror(_ booking: IncomingBooking) throws -> Appointment {
        let plan = BookingImporter.plan(
            bookings: [booking], appointments: [], clients: [], services: [], now: TestClock.now
        )
        return try #require(plan.appointments.first)
    }

    @Test("A move on the server clears the reminder she sent for the old time")
    func moveClearsReminder() throws {
        let booking = makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: 5)
        var visit = try mirror(booking)
        visit.reminderSentAt = TestClock.now
        visit.reminderMarkedSentAt = TestClock.now
        var moved = makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: 6)
        moved.createdAt = booking.createdAt

        let plan = BookingImporter.plan(
            bookings: [moved], appointments: [visit], clients: [], services: [], now: TestClock.now
        )

        let updated = try #require(plan.appointments.first)
        #expect(updated.startsAt == moved.startsAt)
        #expect(updated.reminderSentAt == nil && updated.reminderMarkedSentAt == nil)
    }

    @Test("The same time keeps her reminder")
    func sameTimeKeepsReminder() throws {
        let booking = makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: 5)
        var visit = try mirror(booking)
        visit.reminderSentAt = TestClock.now
        visit.reminderMarkedSentAt = TestClock.now

        let kept = BookingImporter.apply(booking, to: visit, now: TestClock.now)

        #expect(kept.reminderSentAt == TestClock.now && kept.reminderMarkedSentAt == TestClock.now)
    }
}
