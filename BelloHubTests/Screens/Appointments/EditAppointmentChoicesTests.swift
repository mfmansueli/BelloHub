//
//  EditAppointmentChoicesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Edit appointment's pushed choice lists (D108): what "New service" and "New add-on" bring back, and the add-ons
/// written as one set.
@Suite("EditAppointmentViewModel choices")
@MainActor
struct EditAppointmentChoicesTests {
    private func loaded(_ store: AppointmentTestStore, visitID: UUID) async -> EditAppointmentViewModel {
        let model = EditAppointmentViewModel(
            appointmentID: visitID, appointments: store.appointments, vault: store.vault,
            toasts: ToastProbe().service, now: { [now = store.now] in now }
        )
        await model.loadAsync()
        return model
    }

    @Test("A service created from the list is offered and chosen")
    func newServiceIsChosen() async throws {
        let store = await AppointmentTestStore()
        let visit = await store.save(hoursFromNow: 24)
        let model = await loaded(store, visitID: visit.id)
        let created = Service(name: "Brow lamination", durationMinutes: 45)

        model.serviceWasCreated(created)

        #expect(model.serviceID == created.id)
        #expect(model.services.contains { $0.id == created.id })
    }

    @Test("An add-on created from the list is added, and the list writes only offered add-ons")
    func addOns() async throws {
        let store = await AppointmentTestStore()
        let visit = await store.save(hoursFromNow: 24)
        let model = await loaded(store, visitID: visit.id)
        let tint = AddOn(id: UUID(), name: "Tint", minutes: 10, priceAmount: nil, isOffered: true, position: 0)

        model.addOnWasCreated(tint)
        #expect(model.addOnIDs == [tint.id])

        model.setAddOns([UUID()])
        #expect(model.addOnIDs.isEmpty)
        model.setAddOns([tint.id])
        #expect(model.addOnIDs == [tint.id])
    }
}
