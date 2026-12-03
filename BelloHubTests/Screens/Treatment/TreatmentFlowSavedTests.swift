//
//  TreatmentFlowSavedTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("TreatmentFlowViewModel: what is done on the Saved step")
@MainActor
struct TreatmentFlowSavedTests {
    @Test("A booking made after the visit checks the return, and a draft checks nothing")
    func returnBooked() async throws {
        let world = try await TreatmentFlowWorld.make()
        world.model.set("Calm session.", for: TreatmentFormField.notesKey)
        await world.model.refreshSaved()
        #expect(world.model.savedProgress == SavedProgress())

        await world.model.finalize()
        await world.model.refreshSaved()
        #expect(world.model.savedProgress.nextAppointment == nil)

        let next = makeAppointment(clientID: world.model.clientID, daysFromNow: 28, status: .booked)
        try await world.repository.save(next)
        await world.model.refreshSaved()
        #expect(world.model.savedProgress.nextAppointment?.id == next.id)
        #expect(SavedNextSteps.current(
            world.model.savedSteps(canRemind: false), done: world.model.savedProgress.done
        ) != .bookReturn)
    }
}
