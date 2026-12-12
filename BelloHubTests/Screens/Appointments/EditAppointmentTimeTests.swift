//
//  EditAppointmentTimeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Date and time on Edit appointment (CV-NA8, D338): Reschedule is this sheet with Date and time in focus.
@Suite("EditAppointmentViewModel time")
@MainActor
struct EditAppointmentTimeTests {
    private func makeModel(_ world: CalendarWorld, id: UUID) -> EditAppointmentViewModel {
        EditAppointmentViewModel(
            appointmentID: id, appointments: world.appointments, vault: world.vault, timeZoneID: "America/Sao_Paulo",
            time: RescheduleViewModel(
                appointmentID: id, timeZoneID: "America/Sao_Paulo", appointments: world.appointments,
                timeBlocks: world.timeBlocks, bookingSetup: world.bookingSetup, vault: world.vault,
                now: { TestClock.now }
            ),
            now: { TestClock.now }
        )
    }

    /// Ana's booked one-hour visit on Friday 15:00.
    private func bookVisit(_ world: CalendarWorld) async throws -> Appointment {
        let visit = makeVisit(clientID: world.ana.id, start: friday("15:00"), serviceName: "Glow Facial")
        try await world.appointments.book(visit)
        return visit
    }

    @Test("Edit opens on the visit's own day and time, and Save waits until something changes")
    func opensOnItsOwnTime() async throws {
        let world = try await CalendarWorld.make()
        let visit = try await bookVisit(world)
        let model = makeModel(world, id: visit.id)
        await model.loadAsync()
        #expect(model.phase == .editing && model.time?.phase == .choosing)
        #expect(model.time?.start == visit.startsAt)
        #expect(model.time?.offeredDays.contains { $0.day == model.time?.day } == true)
        #expect(!model.changesTime && !model.hasChanges && !model.canSave)
    }

    @Test("A new time alone is moved by Reschedule's one owner, and the sheet says Moved instead of closing")
    func movesTheTime() async throws {
        let world = try await CalendarWorld.make()
        let visit = try await bookVisit(world)
        let model = makeModel(world, id: visit.id)
        await model.loadAsync()
        model.time?.selectDay(TestClock.date("2026-10-03 00:00"))
        model.time?.selectStart(TestClock.date("2026-10-03 11:00"))
        #expect(model.changesTime && !model.changesDetails && model.canSave)
        #expect(await model.saveAsync())
        let moved = try #require(model.moved)
        #expect(moved.startsAt == TestClock.date("2026-10-03 11:00") && moved.rescheduleCount == 1)
        #expect(!model.didSave, "the sheet stays to offer the client's message")
        #expect(try await world.appointments.appointment(id: visit.id)?.startsAt == moved.startsAt)
    }

    @Test("A longer service and a new time: the rest is saved first and the move keeps the new length")
    func movesWithTheNewLength() async throws {
        let world = try await CalendarWorld.make()
        let longer = Service(name: "Deep Cleansing", durationMinutes: 120)
        try await world.repository.save([longer])
        let visit = try await bookVisit(world)
        let model = makeModel(world, id: visit.id)
        await model.loadAsync()
        model.serviceID = longer.id
        #expect(model.time?.lengthMinutes == 120, "the free times fit the edited length")
        model.time?.selectDay(TestClock.date("2026-10-03 00:00"))
        model.time?.selectStart(TestClock.date("2026-10-03 11:00"))
        #expect(await model.saveAsync())
        let stored = try #require(try await world.appointments.appointment(id: visit.id))
        #expect(stored.serviceName == "Deep Cleansing" && stored.totalMinutes == 120)
        #expect(stored.startsAt == TestClock.date("2026-10-03 11:00"))
        #expect(stored.endsAt == TestClock.date("2026-10-03 13:00"))
    }
}
