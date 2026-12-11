//
//  NewAppointmentChoicesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The choices of New appointment made on pushed lists (D110): clients, recent shortcuts, add-ons, and what "New
/// service" and "New add-on" bring back.
@Suite("NewAppointmentViewModel choices")
@MainActor
struct NewAppointmentChoicesTests {
    private func loaded(_ world: CalendarWorld) async -> NewAppointmentViewModel {
        let model = NewAppointmentViewModel(
            clientID: nil, startsAt: nil, timeZoneID: "America/Sao_Paulo", appointments: world.appointments,
            timeBlocks: world.timeBlocks, bookingSetup: world.bookingSetup, vault: world.vault,
            catalogProvider: FakeHealthFormCatalogProvider(), now: { TestClock.now }
        )
        await model.loadAsync()
        return model
    }

    @Test("CV-NA2: the client list leaves archived clients out, puts the recent ones first, and lists each once")
    func clientChoices() async throws {
        let world = try await CalendarWorld.make()
        let archived = Client(name: "Ana Archived", isArchived: true, createdAt: TestClock.days(-9))
        _ = try await world.repository.save(archived)
        let model = await loaded(world)
        #expect(model.choosableClients.map(\.name) == ["Ana Costa", "Beatriz Lima"])
        let recent = RecentClients.pick(clients: model.clients, appointments: model.recentVisits, now: TestClock.now)
        #expect(Array(model.pickerClients.prefix(recent.count)) == recent)
        #expect(Set(model.pickerClients.map(\.id)).count == model.pickerClients.count)
        #expect(!model.pickerClients.contains { $0.isArchived })
    }

    @Test("Add-ons chosen in the list keep only offered ones")
    func setAddOns() async throws {
        let world = try await CalendarWorld.make()
        let led = AddOn(id: UUID(), name: "LED light", minutes: 15, priceAmount: nil, isOffered: true, position: 0)
        try await world.repository.save(led)
        let model = await loaded(world)
        model.setAddOns([led.id, UUID()])
        #expect(model.addOnIDs == [led.id])
    }

    @Test("A service created from the list comes back chosen")
    func newServiceIsChosen() async throws {
        let world = try await CalendarWorld.make()
        let model = await loaded(world)
        let created = Service(name: "Brow lamination", durationMinutes: 45, position: 5)
        try await world.repository.save(created)
        await model.servicesDidChange()
        #expect(model.serviceID == created.id)
    }

    @Test("An add-on created from the list is added to the visit")
    func newAddOnIsChosen() async throws {
        let world = try await CalendarWorld.make()
        let model = await loaded(world)
        let created = AddOn(id: UUID(), name: "Tint", minutes: 10, priceAmount: nil, isOffered: true, position: 0)
        try await world.repository.save(created)
        await model.addOnsDidChange()
        #expect(model.addOnIDs.contains(created.id))
    }
}
