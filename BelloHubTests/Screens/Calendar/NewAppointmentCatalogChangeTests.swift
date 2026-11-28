//
//  NewAppointmentCatalogChangeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Edit and Delete on New appointment's pushed service and add-on lists (PICK-2): after either, the lists are read
/// again and a choice that is gone, or no longer offered, leaves the visit.
@Suite("NewAppointmentViewModel catalog changes")
@MainActor
struct NewAppointmentCatalogChangeTests {
    private func loaded(_ world: CalendarWorld) async -> NewAppointmentViewModel {
        let model = NewAppointmentViewModel(
            clientID: nil, startsAt: nil, timeZoneID: "America/Sao_Paulo", appointments: world.appointments,
            timeBlocks: world.timeBlocks, bookingSetup: world.bookingSetup, vault: world.vault,
            catalogProvider: FakeHealthFormCatalogProvider(), now: { TestClock.now }
        )
        await model.loadAsync()
        return model
    }

    @Test("A deleted service leaves the list, and the visit no longer has it when it was the chosen one")
    func deletedServiceIsDropped() async throws {
        let world = try await CalendarWorld.make()
        let model = await loaded(world)
        model.selectService(world.deep.id)

        try await world.repository.deleteService(id: world.deep.id)
        await model.servicesDidChange()

        #expect(model.serviceID == nil)
        #expect(!model.services.contains { $0.id == world.deep.id })
    }

    @Test("Deleting another service keeps the chosen one")
    func otherDeletionKeepsChoice() async throws {
        let world = try await CalendarWorld.make()
        let model = await loaded(world)
        model.selectService(world.glow.id)

        try await world.repository.deleteService(id: world.deep.id)
        await model.servicesDidChange()

        #expect(model.serviceID == world.glow.id)
    }

    @Test("A chosen service switched off in its editor is dropped; a renamed one stays chosen with its new name")
    func editedService() async throws {
        let world = try await CalendarWorld.make()
        let model = await loaded(world)
        model.selectService(world.glow.id)
        var renamed = world.glow
        renamed.name = "Glow Facial Deluxe"
        try await world.repository.save(renamed)

        await model.servicesDidChange()
        #expect(model.selectedService?.name == "Glow Facial Deluxe")

        renamed.isActive = false
        try await world.repository.save(renamed)
        await model.servicesDidChange()
        #expect(model.serviceID == nil)
    }

    // MARK: - Add-ons

    @Test("A deleted add-on leaves the list and the visit; the other chosen ones stay")
    func deletedAddOnIsDropped() async throws {
        let world = try await CalendarWorld.make()
        let led = AddOn(id: UUID(), name: "LED light", minutes: 15, priceAmount: nil, isOffered: true, position: 0)
        let tint = AddOn(id: UUID(), name: "Tint", minutes: 10, priceAmount: nil, isOffered: true, position: 1)
        try await world.repository.save(led)
        try await world.repository.save(tint)
        let model = await loaded(world)
        model.setAddOns([led.id, tint.id])

        try await world.repository.deleteAddOn(id: led.id)
        await model.addOnsDidChange()

        #expect(model.addOnIDs == [tint.id])
        #expect(model.addOns.map(\.id) == [tint.id])
    }

    @Test("An add-on switched off in its editor leaves the visit")
    func switchedOffAddOnIsDropped() async throws {
        let world = try await CalendarWorld.make()
        var led = AddOn(id: UUID(), name: "LED light", minutes: 15, priceAmount: nil, isOffered: true, position: 0)
        try await world.repository.save(led)
        let model = await loaded(world)
        model.setAddOns([led.id])

        led.isOffered = false
        try await world.repository.save(led)
        await model.addOnsDidChange()

        #expect(model.addOnIDs.isEmpty && model.addOns.isEmpty)
    }
}
