//
//  NewAppointmentBookTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The corner Book (decision 2, CV-NA3, D316) and the note for this visit (decision 6, D318).
@MainActor
@Suite("NewAppointmentViewModel Book")
struct NewAppointmentBookTests {
    private func makeModel(_ world: CalendarWorld, clientID: UUID?, startsAt: Date?) -> NewAppointmentViewModel {
        NewAppointmentViewModel(
            clientID: clientID, startsAt: startsAt, timeZoneID: "America/Sao_Paulo",
            appointments: world.appointments, timeBlocks: world.timeBlocks, bookingSetup: world.bookingSetup,
            vault: world.vault, catalogProvider: FakeHealthFormCatalogProvider(), now: { TestClock.now }
        )
    }

    @Test("CV-NA3: Book with something missing says what, in order, and books nothing")
    func bookSaysWhatIsMissing() async throws {
        let world = try await CalendarWorld.make()
        let model = makeModel(world, clientID: nil, startsAt: nil)
        await model.loadAsync()
        #expect(!model.showsClientHint && !model.showsTimeHint)
        #expect(model.book() == .client)
        #expect(model.showsClientHint && model.showsTimeHint)
        model.selectClient(world.ana.id)
        #expect(model.book() == .time)
        #expect(!model.showsClientHint && model.showsTimeHint)
        #expect(try await world.appointments.appointments(for: world.ana.id).isEmpty)
    }

    @Test("Decision 6: the note for this visit is stored with it, trimmed; a blank one stores nothing")
    func noteIsStored() async throws {
        let world = try await CalendarWorld.make()
        let model = makeModel(world, clientID: world.ana.id, startsAt: friday("15:00"))
        await model.loadAsync()
        let opened = model.choices
        model.note = "  has a question about the peel \n"
        #expect(model.choices != opened, "Cancel asks before dropping the note")
        #expect(await model.bookAsync())
        let stored = try await world.appointments.appointments(for: world.ana.id)
        #expect(stored.first?.privateNote == "has a question about the peel")
        #expect(stored.first?.isNoteByClient == false)
        let blank = makeModel(world, clientID: world.beatriz.id, startsAt: friday("16:30"))
        await blank.loadAsync()
        blank.note = "   "
        #expect(await blank.bookAsync())
        #expect(try await world.appointments.appointments(for: world.beatriz.id).first?.privateNote == nil)
    }
}
