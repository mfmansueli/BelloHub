//
//  SessionPlanViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of one treatment plan (4.8, D62-9): a new plan for a client, or one she already has. The form
/// (service, sessions, weeks between them, sessions done before, her notes, the rebook reminder), the timeline the
/// numbers and the linked visits give, "Book session n" with the plan's day, and finishing, stopping or resuming it.
/// It reads the vault again on every change, so a session booked from here shows as booked at once.
@MainActor
@Observable
final class SessionPlanViewModel {
    let clientID: UUID
    private(set) var client: Client?
    /// The stored plan; nil while she writes a new one.
    private(set) var existing: SessionPlan?
    private(set) var appointments: [Appointment] = []
    private(set) var marks: [RecordMark] = []
    /// Her active services, plus the plan's own when it was switched off since.
    private(set) var services: [Service] = []
    private(set) var business: AgendaBusinessContext
    private(set) var isLoading = true
    private(set) var isMissing = false
    private(set) var errorMessage: String?
    private(set) var saveErrorMessage: String?
    private(set) var isSaving = false
    /// The last save worked; the screen says "Saved" until she edits again.
    private(set) var didSave = false
    var draft = SessionPlanDraft() {
        didSet { if draft != oldValue { didSave = false } }
    }
    /// The form as it opened (a new plan's starting values), so Back turns into Cancel only once she changed it.
    private(set) var openedDraft = SessionPlanDraft()

    private let planID: UUID?
    private let vault: VaultService
    private let appointmentService: AppointmentService
    private let profile: ProfileService
    private let toasts: ToastService
    private let now: @Sendable () -> Date
    private let makeID: @Sendable () -> UUID
    /// She moved the weeks stepper herself: picking a service no longer replaces them with the service's interval.
    private var intervalChosen = false
    private let listeners = TaskBag()

    init(
        clientID: UUID, planID: UUID? = nil, vault: VaultService, appointments: AppointmentService,
        profile: ProfileService, toasts: ToastService = ToastService(),
        now: @escaping @Sendable () -> Date = { Date() }, makeID: @escaping @Sendable () -> UUID = { UUID() }
    ) {
        self.clientID = clientID
        self.planID = planID
        self.vault = vault
        appointmentService = appointments
        self.profile = profile
        self.toasts = toasts
        self.now = now
        self.makeID = makeID
        business = AgendaBusinessContext(profile: profile.profile)
    }

    // MARK: - Derived

    var isNew: Bool { existing == nil }

    /// The form differs from what is stored (always true for a new plan).
    var hasChanges: Bool {
        existing.map { draft != SessionPlanDraft(plan: $0) } ?? true
    }

    /// She changed the form since it opened (a new plan counts only once she touched it): Cancel asks first.
    var isEdited: Bool {
        existing.map { draft != SessionPlanDraft(plan: $0) } ?? (draft != openedDraft)
    }

    var canSave: Bool {
        !isSaving && hasChanges && SessionPlanRules.canSave(draft)
    }

    /// The steps the draft would give, drawn from the visits linked to the plan, so changing a number moves the dates
    /// at once.
    var timeline: SessionPlanProgress {
        let plan = SessionPlanRules.plan(
            from: draft, clientID: clientID, existing: existing, services: services, now: now(),
            id: existing?.id ?? clientID
        )
        return SessionPlanProgress.make(
            plan: plan, appointments: appointments, marks: marks, calendar: business.calendar
        )
    }

    /// Where the stored plan stands; nil for a new one.
    var status: SessionPlanStatus? {
        existing.map { SessionPlanStatus.of($0, progress: timeline) }
    }

    /// "Book session n": a running plan with the form saved and a session with nothing booked for it.
    var sessionToBook: Int? {
        guard status == .active, !hasChanges else { return nil }
        return timeline.sessionToBook
    }

    /// New appointment for the next session: the plan's service and its day (the interval after the last session).
    var bookingSheet: AgendaSheet? {
        guard let plan = existing, sessionToBook != nil else { return nil }
        return .newAppointment(
            clientID: clientID, startsAt: nil,
            prefill: NewAppointmentPrefill(
                serviceID: plan.serviceID, sessionPlanID: plan.id, day: timeline.nextSuggestedDate
            )
        )
    }

    var selectedService: Service? { services.first { $0.id == draft.serviceID } }

    // MARK: - Loading

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        business = AgendaBusinessContext(profile: profile.profile)
        guard let repository = vault.repository else {
            isLoading = false
            errorMessage = String(interface: LocalizedStringResource("sessionPlan.error.load"))
            return
        }
        do {
            guard let loaded = try await repository.client(id: clientID) else {
                isMissing = true
                isLoading = false
                return
            }
            let plans = try await repository.sessionPlans(for: clientID)
            // After a new plan's first save, a retry reads that plan, not a blank form.
            let id = planID ?? existing?.id
            let stored = id.flatMap { id in plans.first { $0.id == id } }
            if id != nil, stored == nil {
                isMissing = true
                isLoading = false
                return
            }
            let all = try await repository.services()
            services = all.filter { $0.isActive || $0.id == stored?.serviceID }
            try await readVisits(repository)
            let isFirstLoad = client == nil
            client = loaded
            existing = stored
            if isFirstLoad {
                draft = stored.map(SessionPlanDraft.init(plan:)) ?? newDraft()
                openedDraft = draft
            }
            errorMessage = nil
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = String(interface: LocalizedStringResource("sessionPlan.error.load"))
        }
    }

    /// Reads the visits again after every change in the vault (a session booked from here, a visit recorded), while
    /// the screen shows.
    func startListening() {
        guard let repository = vault.repository else { return }
        let changes = repository.clients()
        listeners.add([Task { [weak self] in
            for await _ in changes {
                guard let self, !Task.isCancelled else { return }
                try? await readVisits(repository)
            }
        }])
    }

    func stopListening() {
        listeners.cancelAll()
    }

    // MARK: - Editing

    func selectService(_ id: UUID?) {
        // A package fills in its service, sessions and interval (D184); she can still change them.
        if let terms = services.first(where: { $0.id == id }).flatMap(PackageRules.planTerms(of:)) {
            draft.serviceID = terms.serviceID
            setTotalSessions(terms.sessions)
            setIntervalWeeks(terms.intervalWeeks)
            return
        }
        draft.serviceID = id
        // Her own interval for this service, when the service has one; the app never proposes one of its own.
        if isNew, !intervalChosen, let weeks = selectedService?.followUpWeeks,
           SessionPlanRules.intervalWeekRange.contains(weeks) {
            draft.intervalWeeks = weeks
        }
    }

    /// "New service" on the pushed list (D108): the service just created is offered and chosen.
    func serviceWasCreated(_ service: Service) {
        if !services.contains(where: { $0.id == service.id }) { services.append(service) }
        selectService(service.id)
    }

    /// Edit or Delete on the pushed service list (PICK-2): reads her services again (the active ones, plus the stored
    /// plan's own). A chosen service that is gone, or switched off and not the plan's own, goes back to "No service".
    func servicesDidChange() async {
        guard let all = try? await vault.repository?.services() else { return }
        services = all.filter { $0.isActive || $0.id == existing?.serviceID }
        if let id = draft.serviceID, !services.contains(where: { $0.id == id }) { draft.serviceID = nil }
    }

    func setIntervalWeeks(_ weeks: Int) {
        intervalChosen = true
        draft.intervalWeeks = weeks
    }

    func setTotalSessions(_ total: Int) {
        draft.totalSessions = total
        draft.sessionsBefore = min(draft.sessionsBefore, SessionPlanRules.beforeRange(totalSessions: total).upperBound)
    }

    // MARK: - Saving

    func save() {
        Task { await saveAsync() }
    }

    func saveAsync() async {
        guard canSave else { return }
        let plan = SessionPlanRules.plan(
            from: draft, clientID: clientID, existing: existing, services: services, now: now(), id: makeID()
        )
        await store(plan, said: AgendaToast.planSaved)
    }

    /// Ends the plan: no more reminders, not offered when booking. Its visits stay where they are.
    func end(_ ending: SessionPlanEnding) {
        guard let existing else { return }
        let said = ending == .finished ? AgendaToast.planFinished : AgendaToast.planStopped
        Task { await store(SessionPlanRules.ended(existing, as: ending, now: now()), said: said) }
    }

    func resume() {
        guard let existing else { return }
        Task { await store(SessionPlanRules.resumed(existing), said: AgendaToast.planResumed) }
    }

    func dismissSaveError() {
        saveErrorMessage = nil
    }

    // MARK: - Private

    /// `said` is what VoiceOver hears once it is stored: the label and the status notice change in place (W30, W31).
    private func store(_ plan: SessionPlan, said: String) async {
        guard !isSaving else { return }
        guard let repository = vault.repository else {
            // W30: the vault is closed; this used to do nothing.
            toasts.show(AgendaToast.planSaveFailed, kind: .problem)
            return
        }
        isSaving = true
        defer { isSaving = false }
        do {
            try await repository.save(plan)
            existing = plan
            draft = SessionPlanDraft(plan: plan)
            didSave = true
            saveErrorMessage = nil
            toasts.announce(said, haptic: true)
        } catch {
            saveErrorMessage = String(interface: LocalizedStringResource("sessionPlan.error.save"))
        }
    }

    private func readVisits(_ repository: any ClientRecordRepository) async throws {
        appointments = try await appointmentService.appointments(for: clientID)
        marks = try await repository.recordMarks().filter { $0.clientID == clientID }
    }

    /// A new plan starts on her last visit's service when it is still offered.
    private func newDraft() -> SessionPlanDraft {
        var draft = SessionPlanDraft()
        let last = appointments.filter { $0.status == .completed }.max { $0.startsAt < $1.startsAt }
        if let serviceID = last?.serviceID, services.contains(where: { $0.id == serviceID }) {
            draft.serviceID = serviceID
            if let weeks = services.first(where: { $0.id == serviceID })?.followUpWeeks,
               SessionPlanRules.intervalWeekRange.contains(weeks) {
                draft.intervalWeeks = weeks
            }
        }
        return draft
    }
}
