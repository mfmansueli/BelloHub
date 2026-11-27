//
//  SessionPlanViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("SessionPlanViewModel")
@MainActor
struct SessionPlanViewModelTests {
    private let planID = UUID()

    private func makeModel(
        _ store: AppointmentTestStore, clientID: UUID? = nil, planID: UUID? = nil, toasts: ToastProbe = ToastProbe()
    ) -> SessionPlanViewModel {
        SessionPlanViewModel(
            clientID: clientID ?? store.client.id, planID: planID, vault: store.vault,
            appointments: store.appointments, profile: store.profile, toasts: toasts.service,
            now: { [now = store.now] in now }, makeID: { [id = self.planID] in id }
        )
    }

    private func storedPlan(_ store: AppointmentTestStore, serviceID: UUID? = nil) async -> SessionPlan {
        let plan = SessionPlan(
            clientID: store.client.id, name: "Peeling", serviceID: serviceID, totalSessions: 3, intervalWeeks: 2,
            startDate: store.now.addingTimeInterval(-21 * 86_400), remindToRebook: true
        )
        await store.repository.save(plan)
        return plan
    }

    @Test("A client without a plan starts a blank one that cannot be saved until it has a service or a name")
    func startsBlank() async {
        let store = await AppointmentTestStore()
        let model = makeModel(store)

        await model.loadAsync()

        #expect(!model.isLoading)
        #expect(model.client?.id == store.client.id)
        #expect(model.isNew && model.status == nil)
        #expect(model.draft == SessionPlanDraft())
        #expect(!model.canSave)

        model.draft.name = "Laser, 6 sessions"

        #expect(model.canSave)
    }

    @Test("Choosing a service on a new plan takes the service's own interval, unless she set the weeks herself")
    func serviceInterval() async {
        let store = await AppointmentTestStore()
        let laser = makeService(name: "Laser", followUpWeeks: 6)
        let peel = makeService(name: "Peel", followUpWeeks: 3)
        await store.repository.save(laser)
        await store.repository.save(peel)
        let model = makeModel(store)
        await model.loadAsync()

        model.selectService(laser.id)
        #expect(model.draft.intervalWeeks == 6 && model.selectedService?.name == "Laser")

        model.setIntervalWeeks(2)
        model.selectService(peel.id)
        #expect(model.draft.intervalWeeks == 2)
    }

    @Test("Fewer sessions bring the sessions done before down with them")
    func totalCapsBefore() async {
        let store = await AppointmentTestStore()
        let model = makeModel(store)
        await model.loadAsync()
        model.draft.sessionsBefore = 5

        model.setTotalSessions(3)

        #expect(model.draft.sessionsBefore == 2)
    }

    @Test("Saving stores the plan with the injected id, and editing again clears Saved")
    func savesThePlan() async {
        let store = await AppointmentTestStore()
        let model = makeModel(store)
        await model.loadAsync()
        model.draft.name = "Laser"
        model.draft.totalSessions = 4
        model.draft.intervalWeeks = 3
        model.draft.notes = "Legs first"

        await model.saveAsync()

        #expect(model.didSave)
        #expect(model.saveErrorMessage == nil)
        #expect(model.existing?.id == planID)
        #expect(!model.hasChanges && !model.canSave)
        let stored = await store.repository.sessionPlans(for: store.client.id)
        #expect(stored.count == 1)
        #expect(stored.first?.name == "Laser" && stored.first?.notes == "Legs first")
        #expect(stored.first?.totalSessions == 4 && stored.first?.intervalWeeks == 3)
        #expect(model.timeline.totalSessions == 4)

        model.draft.name = "Laser legs"

        #expect(!model.didSave && model.canSave)
    }

    @Test("Saving, finishing and resuming are said to VoiceOver; the screen shows each in place (W30, W31)")
    func planChangesAreAnnounced() async throws {
        let store = await AppointmentTestStore()
        let toasts = ToastProbe()
        let model = makeModel(store, toasts: toasts)
        await model.loadAsync()
        model.draft.name = "Laser"

        await model.saveAsync()
        #expect(toasts.lastLine == AgendaToast.planSaved)

        model.end(.finished)
        #expect(await Wait.untilMain { toasts.lastLine == AgendaToast.planFinished })
        model.resume()
        #expect(await Wait.untilMain { toasts.lastLine == AgendaToast.planResumed })
        #expect(toasts.current == nil, "no pill: the status shows it")
    }

    @Test("Saving again updates the same plan instead of adding one")
    func savingTwiceKeepsOnePlan() async {
        let store = await AppointmentTestStore()
        let model = makeModel(store)
        await model.loadAsync()
        model.draft.name = "Laser"
        await model.saveAsync()

        model.draft.totalSessions = 8
        await model.saveAsync()

        let stored = await store.repository.sessionPlans(for: store.client.id)
        #expect(stored.count == 1)
        #expect(stored.first?.totalSessions == 8)
    }

    @Test("A stored plan opens in the form, unchanged, with Book session 1 and the plan's day")
    func opensTheStoredPlan() async throws {
        let store = await AppointmentTestStore()
        let laser = makeService(name: "Laser")
        await store.repository.save(laser)
        let plan = await storedPlan(store, serviceID: laser.id)
        let model = makeModel(store, planID: plan.id)

        await model.loadAsync()

        #expect(model.existing == plan)
        #expect(model.draft == SessionPlanDraft(plan: plan))
        #expect(!model.canSave)
        #expect(model.status == .active)
        #expect(model.sessionToBook == 1)
        let sheet = try #require(model.bookingSheet)
        #expect(sheet == .newAppointment(
            clientID: store.client.id, startsAt: nil,
            prefill: NewAppointmentPrefill(serviceID: laser.id, sessionPlanID: plan.id, day: plan.startDate)
        ))
    }

    @Test("Unsaved edits hide Book session until she saves")
    func noBookingWithChanges() async {
        let store = await AppointmentTestStore()
        let plan = await storedPlan(store)
        let model = makeModel(store, planID: plan.id)
        await model.loadAsync()

        model.draft.totalSessions = 5

        #expect(model.sessionToBook == nil && model.bookingSheet == nil)
    }

    @Test("A session booked for the plan shows as booked and Book moves to the next one")
    func bookedSession() async {
        let store = await AppointmentTestStore()
        let plan = await storedPlan(store)
        var visit = await store.save(hoursFromNow: 48)
        visit.sessionPlanID = plan.id
        await store.repository.save(visit)
        let model = makeModel(store, planID: plan.id)

        await model.loadAsync()

        #expect(model.timeline.steps.first?.state == .booked)
        #expect(model.sessionToBook == 2)
    }

    @Test("Stopping a plan stores it ended, with no Book session; resuming runs it again")
    func stopAndResume() async {
        let store = await AppointmentTestStore()
        let plan = await storedPlan(store)
        let model = makeModel(store, planID: plan.id)
        await model.loadAsync()

        model.end(.stopped)
        #expect(await Wait.untilMain { model.status == .stopped })
        #expect(model.sessionToBook == nil)
        #expect(await store.repository.sessionPlans(for: store.client.id).first?.ending == .stopped)

        model.resume()
        #expect(await Wait.untilMain { model.status == .active })
        #expect(await store.repository.sessionPlans(for: store.client.id).first?.ending == nil)
    }

    @Test("A plan id that is not there says it is missing")
    func missingPlan() async {
        let store = await AppointmentTestStore()
        let model = makeModel(store, planID: UUID())
        await model.loadAsync()
        #expect(model.isMissing)
        #expect(!model.isLoading)
    }

    @Test("An unknown client says it is missing")
    func missingClient() async {
        let store = await AppointmentTestStore()
        let model = makeModel(store, clientID: UUID())
        await model.loadAsync()
        #expect(model.isMissing)
        #expect(!model.isLoading)
    }

    @Test("A locked vault reports the load error instead of a blank form")
    func lockedVault() async {
        let store = await AppointmentTestStore()
        let model = SessionPlanViewModel(
            clientID: store.client.id, vault: VaultService(repository: nil), appointments: store.appointments,
            profile: store.profile, now: { [now = store.now] in now }
        )
        await model.loadAsync()
        #expect(model.errorMessage != nil)
        #expect(!model.isLoading)
    }
}
