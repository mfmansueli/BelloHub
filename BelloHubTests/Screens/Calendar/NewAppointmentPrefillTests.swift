//
//  NewAppointmentPrefillTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("NewAppointmentViewModel: a hand-off that knows the service")
@MainActor
struct NewAppointmentPrefillTests {
    private func loaded(_ world: CalendarWorld, prefill: NewAppointmentPrefill) async -> NewAppointmentViewModel {
        let model = NewAppointmentViewModel(
            clientID: world.ana.id, startsAt: nil, prefill: prefill, timeZoneID: "America/Sao_Paulo",
            appointments: world.appointments, timeBlocks: world.timeBlocks, bookingSetup: world.bookingSetup,
            vault: world.vault, catalogProvider: FakeHealthFormCatalogProvider(), now: { TestClock.now }
        )
        await model.loadAsync()
        return model
    }

    @Test("Book return opens on the service of the visit just written, not the first one")
    func keepsTheService() async throws {
        let world = try await CalendarWorld.make()
        let model = await loaded(world, prefill: NewAppointmentPrefill(serviceID: world.deep.id))
        #expect(model.selectedService?.id == world.deep.id)
        #expect(model.visitType == .treatment)
    }

    @Test("A check visit after an incident opens as a reaction check")
    func reactionCheck() async throws {
        let world = try await CalendarWorld.make()
        let model = await loaded(world, prefill: NewAppointmentPrefill(visitType: .reactionCheck))
        #expect(model.visitType == .reactionCheck && model.selectedService != nil)
    }

    @Test("A service that was switched off falls back to the first one")
    func goneService() async throws {
        let world = try await CalendarWorld.make()
        var off = world.deep
        off.isActive = false
        try await world.repository.save(off)
        let model = await loaded(world, prefill: NewAppointmentPrefill(serviceID: off.id))
        #expect(model.selectedService?.name == "Glow Facial")
    }
}
