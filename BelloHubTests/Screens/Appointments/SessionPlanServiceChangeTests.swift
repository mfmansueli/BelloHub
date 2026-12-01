//
//  SessionPlanServiceChangeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Edit and Delete on the plan form's pushed service list (PICK-2): the list is read again, and a chosen service
/// that is gone goes back to "No service".
@Suite("SessionPlanViewModel service changes")
@MainActor
struct SessionPlanServiceChangeTests {
    private func makeModel(_ store: AppointmentTestStore, planID: UUID? = nil) -> SessionPlanViewModel {
        SessionPlanViewModel(
            clientID: store.client.id, planID: planID, vault: store.vault, appointments: store.appointments,
            profile: store.profile, toasts: ToastProbe().service, now: { [now = store.now] in now }
        )
    }

    @Test("A deleted service she had chosen leaves the list and the plan form")
    func deletedServiceIsDropped() async {
        let store = await AppointmentTestStore()
        let laser = Service(name: "Laser", durationMinutes: 30)
        let peel = Service(name: "Peel", durationMinutes: 30, position: 1)
        await store.repository.save(laser)
        await store.repository.save(peel)
        let model = makeModel(store)
        await model.loadAsync()
        model.selectService(laser.id)

        await store.repository.deleteService(id: laser.id)
        await model.servicesDidChange()

        #expect(model.draft.serviceID == nil)
        #expect(model.services.map(\.id) == [peel.id])
    }

    @Test("The stored plan's own service stays a choice when it is switched off")
    func plansOwnServiceStays() async {
        let store = await AppointmentTestStore()
        var laser = Service(name: "Laser", durationMinutes: 30)
        await store.repository.save(laser)
        let plan = SessionPlan(
            clientID: store.client.id, name: "Laser", serviceID: laser.id, totalSessions: 3, intervalWeeks: 2,
            startDate: store.now, remindToRebook: false
        )
        await store.repository.save(plan)
        let model = makeModel(store, planID: plan.id)
        await model.loadAsync()

        laser.isActive = false
        await store.repository.save(laser)
        await model.servicesDidChange()

        #expect(model.draft.serviceID == laser.id && model.selectedService != nil)
    }
}
