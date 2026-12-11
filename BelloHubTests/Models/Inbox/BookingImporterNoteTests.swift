//
//  BookingImporterNoteTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Decision 8 (D319): the note the client wrote on the booking page becomes the visit's note, marked "written by the
/// client", when the visit first enters the calendar; a later sync never writes it again.
@Suite("BookingImporter note")
struct BookingImporterNoteTests {
    private func plan(_ booking: IncomingBooking, existing: [Appointment] = []) -> BookingImporter.Plan {
        BookingImporter.plan(bookings: [booking], appointments: existing, clients: [], services: [], now: TestClock.now)
    }

    @Test("An accepted request brings the client's note, trimmed, marked as hers")
    func newVisitTakesTheNote() throws {
        var booking = makeIncomingBooking(status: .confirmed)
        booking.note = "  I have sensitive skin and it's my first time \n"
        let visit = try #require(plan(booking).appointments.first)
        #expect(visit.privateNote == "I have sensitive skin and it's my first time")
        #expect(visit.isNoteByClient)
    }

    @Test("No note, or a blank one, leaves the visit without a note and without the mark")
    func blankNote() throws {
        var booking = makeIncomingBooking(status: .confirmed)
        booking.note = "   "
        let visit = try #require(plan(booking).appointments.first)
        #expect(visit.privateNote == nil && visit.noteByClient == nil && !visit.isNoteByClient)
    }

    @Test("A request still waiting brings nothing; a later sync keeps the professional's own note")
    func neverOverwrites() throws {
        var booking = makeIncomingBooking(status: .confirmed)
        booking.note = "First time"
        #expect(plan({ var waiting = booking; waiting.status = .pendingApproval; return waiting }()).appointments
            .isEmpty)
        var visit = try #require(plan(booking).appointments.first)
        visit.privateNote = "Bring the peel sample"
        visit.noteByClient = nil
        let again = plan(booking, existing: [visit]).appointments
        #expect(again.allSatisfy { $0.privateNote == "Bring the peel sample" && !$0.isNoteByClient })
    }
}
