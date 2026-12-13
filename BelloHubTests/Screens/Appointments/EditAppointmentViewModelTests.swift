//
//  EditAppointmentViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("EditAppointmentViewModel")
@MainActor
struct EditAppointmentViewModelTests {
    private func makeModel(
        _ store: AppointmentTestStore, visitID: UUID, toasts: ToastProbe = ToastProbe()
    ) -> EditAppointmentViewModel {
        EditAppointmentViewModel(
            appointmentID: visitID, appointments: store.appointments, vault: store.vault, toasts: toasts.service,
            now: { [now = store.now] in now }
        )
    }

    @Test("Her private note and a new service are saved on a booked visit")
    func savesNoteAndService() async throws {
        let store = await AppointmentTestStore()
        let service = Service(name: "Deep Cleansing", durationMinutes: 90)
        await store.repository.save(service)
        let visit = await store.save(hoursFromNow: 24)
        let toasts = ToastProbe()
        let model = makeModel(store, visitID: visit.id, toasts: toasts)
        await model.loadAsync()
        #expect(model.phase == .editing && !model.canSave, "nothing changed yet")

        model.note = "Bring the serum"
        model.serviceID = service.id
        #expect(await model.saveAsync())

        let stored = try #require(try await store.visit(visit.id))
        #expect(stored.privateNote == "Bring the serum")
        #expect(stored.serviceName == "Deep Cleansing" && stored.totalMinutes == 90)
        #expect(model.didSave)
        // W21: a visit made by hand tells nobody; the pill says it was saved.
        #expect(toasts.current?.kind == .done)
        #expect(toasts.current?.message == AgendaToast.saved)
    }

    @Test("A new service on a link visit says the client gets an email (W21)")
    func linkVisitServiceChangeSaysTheClientIsTold() async throws {
        let store = await AppointmentTestStore()
        let service = Service(name: "Deep Cleansing", durationMinutes: 60)
        await store.repository.save(service)
        let visit = await store.save(hoursFromNow: 24, bookingID: "b2")
        let toasts = ToastProbe()
        let model = makeModel(store, visitID: visit.id, toasts: toasts)
        await model.loadAsync()

        model.serviceID = service.id
        #expect(await model.saveAsync())

        #expect(toasts.current?.kind == .sent)
        #expect(toasts.current?.message == AgendaToast.savedClientTold)
    }

    @Test("A link visit can change its service (WORK-07), and its note is saved on the iPhone only")
    func linkVisitNoteOnly() async throws {
        let store = await AppointmentTestStore()
        let visit = await store.save(hoursFromNow: 24, bookingID: "b1")
        let model = makeModel(store, visitID: visit.id)
        await model.loadAsync()

        model.note = "Prefers the quiet room"
        #expect(model.canChangeService)
        #expect(await model.saveAsync())

        let stored = try #require(try await store.visit(visit.id))
        #expect(stored.privateNote == "Prefers the quiet room")
        #expect(LinkVisitChange.change(from: visit, to: stored) == nil, "the booking site hears nothing of the note")
    }

    @Test("Decision 9: a longer service that runs into the next visit is said, and her own visit can still be saved")
    func overlapIsSaidNotBlocking() async throws {
        let store = await AppointmentTestStore()
        let service = Service(name: "Deep Cleansing", durationMinutes: 120)
        await store.repository.save(service)
        let visit = await store.save(hoursFromNow: 24)
        await store.save(hoursFromNow: 25.5)
        let model = makeModel(store, visitID: visit.id)
        await model.loadAsync()

        model.serviceID = service.id

        #expect(model.overlaps.count == 1 && model.canSave)
    }

    @Test("A completed visit opens as closed")
    func closedVisit() async {
        let store = await AppointmentTestStore()
        let visit = await store.save(hoursFromNow: -3, status: .completed)
        let model = makeModel(store, visitID: visit.id)

        await model.loadAsync()

        #expect(model.phase == .closed && !model.canSave)
    }
    // MARK: - Treatment plan (FT-02)

    @discardableResult
    private func savePlan(_ store: AppointmentTestStore, name: String, ended: Bool = false) async -> SessionPlan {
        let plan = SessionPlan(
            clientID: store.client.id, name: name, totalSessions: 6, intervalWeeks: 4,
            startDate: store.now.addingTimeInterval(-30 * 86_400), remindToRebook: true,
            endedAt: ended ? store.now : nil, ending: ended ? .finished : nil
        )
        await store.repository.save(plan)
        return plan
    }

    @Test("A booked visit is put in one of the client's running plans, and only that is saved")
    func linksVisitToPlan() async throws {
        let store = await AppointmentTestStore()
        let plan = await savePlan(store, name: "Legs, spring")
        await savePlan(store, name: "Old series", ended: true)
        let visit = await store.save(hoursFromNow: 24, bookingID: "b1")
        let model = makeModel(store, visitID: visit.id)
        await model.loadAsync()
        #expect(model.planChoices.map(\.id) == [plan.id], "an ended plan is not offered")
        #expect(model.sessionPlanID == nil && !model.canSave)

        model.sessionPlanID = plan.id
        #expect(model.session(in: try #require(model.planChoices.first)) == 1)
        #expect(await model.saveAsync())

        let stored = try #require(try await store.visit(visit.id))
        #expect(stored.sessionPlanID == plan.id)
        #expect(LinkVisitChange.change(from: visit, to: stored) == nil, "the booking page never hears of plans")
    }

    @Test("A visit already in a plan opens on it, keeps an ended plan offered, and can leave it")
    func keepsAndRemovesLink() async throws {
        let store = await AppointmentTestStore()
        let plan = await savePlan(store, name: "Old series", ended: true)
        var visit = await store.save(hoursFromNow: 24)
        visit.sessionPlanID = plan.id
        await store.repository.save(visit)
        let model = makeModel(store, visitID: visit.id)
        await model.loadAsync()
        #expect(model.planChoices.map(\.id) == [plan.id] && model.sessionPlanID == plan.id)
        #expect(!model.canSave, "opening on its plan is no change")

        model.sessionPlanID = nil
        #expect(await model.saveAsync())

        #expect(try await store.visit(visit.id)?.sessionPlanID == nil)
    }

    @Test("A client with no plan shows no picker, and a save keeps the visit's link untouched")
    func noPlans() async throws {
        let store = await AppointmentTestStore()
        let visit = await store.save(hoursFromNow: 24)
        let model = makeModel(store, visitID: visit.id)
        await model.loadAsync()

        model.note = "Window seat"
        #expect(model.planChoices.isEmpty)
        #expect(await model.saveAsync())
        #expect(try await store.visit(visit.id)?.sessionPlanID == nil)
    }
}
