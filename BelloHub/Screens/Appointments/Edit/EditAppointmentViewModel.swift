//
//  EditAppointmentViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the Edit appointment sheet (D62-7, WORK-07, CV-NA8): the service, the add-ons and the guests
/// (on a visit the booking site knows they reach it through `updateBookingByOwner`), the treatment plan it is a session
/// of (FT-02, on the iPhone only), her private note, and the day and time (`time`, D338: Reschedule is this sheet with
/// Date and time in focus). The rules are `AppointmentEditRules`; a new time is moved by
/// `AppointmentService.reschedule`, its one owner, after the rest is saved.
@MainActor
@Observable
final class EditAppointmentViewModel {
    enum Phase: Equatable {
        case loading
        case notFound
        /// Completed, cancelled or a no-show: history, no longer editable.
        case closed
        case editing
    }

    private(set) var phase = Phase.loading
    private(set) var appointment: Appointment?
    /// Her active services, offered in the picker.
    private(set) var services: [Service] = []
    /// The service chosen; nil keeps the visit's own (a service switched off or deleted since).
    var serviceID: UUID? { didSet { syncTimeLength() } }
    /// The options of the chosen service (D183), as the visit has them until she picks others.
    var optionIDs: [UUID] = [] { didSet { syncTimeLength() } }
    var note = ""
    /// The add-ons she offers, in her order; `availableAddOns` shows the ones that go with the chosen service.
    private var offeredAddOns: [AddOn] = []
    private(set) var addOnIDs: Set<UUID> = [] { didSet { syncTimeLength() } }
    /// One field per guest; a name is optional (D48).
    private(set) var guestNames: [String] = [] { didSet { syncTimeLength() } }
    /// The client's running plans, plus the one the visit is in (`SessionPlanChoice.choices`); empty hides the picker.
    private(set) var planChoices: [SessionPlanChoice] = []
    /// The plan chosen; nil is "No plan".
    var sessionPlanID: UUID?
    /// What the picker started on, so only her own choice is stored.
    private var loadedPlanID: UUID?
    private(set) var isSaving = false
    private(set) var didSave = false
    private(set) var errorMessage: String?
    private(set) var saveErrorMessage: String?
    /// The visits around this one, for "runs into another visit".
    private var nearby: [Appointment] = []
    /// The visit as moved, once Save moved it: the sheet then offers to tell the client (WORK-22).
    private(set) var moved: Appointment?

    let appointmentID: UUID
    /// The day and time (CV-NA8); nil where a test edits only the rest.
    let time: RescheduleViewModel?
    private let appointments: AppointmentService
    private let vault: VaultService
    private let clientLinks: ClientLinkService?
    private let toasts: ToastService
    private let timeZoneID: String
    private let locale: String?
    private let now: @Sendable () -> Date

    init(
        appointmentID: UUID, appointments: AppointmentService, vault: VaultService,
        clientLinks: ClientLinkService? = nil, toasts: ToastService = ToastService(),
        timeZoneID: String = TimeZone.current.identifier, locale: String? = nil, time: RescheduleViewModel? = nil,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.appointmentID = appointmentID
        self.time = time
        self.appointments = appointments
        self.vault = vault
        self.clientLinks = clientLinks
        self.toasts = toasts
        self.timeZoneID = timeZoneID
        self.locale = locale
        self.now = now
    }

    // MARK: - Reading

    var canChangeService: Bool { appointment.map(AppointmentEditRules.canChangeService) ?? false }

    var canChangeExtras: Bool { appointment.map(AppointmentEditRules.canChangeExtras) ?? false }

    var canAddGuest: Bool { canChangeExtras && guestNames.count < NewAppointmentViewModel.maximumGuests }

    /// The visit's own service is not among the active ones: the picker offers it by its name, as "keep it".
    var keepsUnlistedService: Bool {
        guard let appointment else { return false }
        return !services.contains { $0.id == appointment.serviceID }
    }

    private var chosenService: Service? { services.first { $0.id == serviceID } }

    /// The add-ons she can tick: hers that show with the chosen service ("Shows with", D190; every one while the visit
    /// keeps a service no longer on her list), then the ones the visit was booked with that are not among them, kept
    /// as they were booked. The same rule as New appointment (`AddOnShowsWith`).
    var availableAddOns: [AppointmentAddOn] {
        let shown = AddOnShowsWith.offered(offeredAddOns, with: chosenService)
            .map { AppointmentAddOn(addOnID: $0.id, name: $0.name, minutes: $0.minutes) }
        let shownIDs = Set(shown.map(\.addOnID))
        return shown + (appointment?.addOns ?? []).filter { !shownIDs.contains($0.addOnID) }
    }

    /// The ones of `availableAddOns` that are on her list, so their rows offer Edit and Delete (PICK-2); the others are
    /// the visit's own, kept as they were booked.
    var offeredAddOnIDs: Set<UUID> { Set(offeredAddOns.map(\.id)) }

    /// Whether the chosen service still needs its options (a service with options asks for them, D183).
    var needsOptions: Bool { chosenService.map { !ServiceOptionRules.isValidChoice(optionIDs, for: $0) } ?? false }

    /// The service row's value: "Laser hair removal: Underarm + Upper lip".
    var serviceSummary: String? {
        chosenService.map { ServiceChooserRules.summary(of: $0, options: optionIDs) }
    }

    /// The chooser's answer: the service and its options.
    func chooseService(_ id: UUID?, options: [UUID]) {
        serviceID = id
        optionIDs = options
    }

    private var change: AppointmentEditRules.Change {
        AppointmentEditRules.Change(
            service: chosenService,
            options: chosenService.map { ServiceOptionRules.chosen(optionIDs, of: $0) } ?? [],
            addOns: availableAddOns.filter { addOnIDs.contains($0.addOnID) },
            guests: guestNames, note: note,
            plan: sessionPlanID == loadedPlanID ? .keep : .set(sessionPlanID)
        )
    }

    /// What would be stored.
    var preview: Appointment? {
        appointment.map { AppointmentEditRules.edited($0, change: change) }
    }

    /// The visits the chosen service now runs into at the visit's own time; a new time has its own lines (`time`).
    var overlaps: [Appointment] {
        guard !changesTime else { return [] }
        return preview.map { AppointmentEditRules.overlaps($0, among: nearby) } ?? []
    }

    /// Something other than the time changed.
    var changesDetails: Bool {
        guard let appointment else { return false }
        return AppointmentEditRules.changes(appointment, change: change)
    }

    var hasChanges: Bool { changesDetails || changesTime }

    var canSave: Bool {
        phase == .editing && hasChanges && !needsOptions && !blocksOnOverlap && !isSaving
            && !VisitDuration.exceedsMaximum(preview?.totalMinutes ?? 0) && (!changesTime || canMove)
    }

    /// Decision 9 (D317): running into another visit never stops her own visit; a visit her booking page holds is
    /// re-checked by the server, which would refuse, so Save waits there. A new time never waits (D338): its lines
    /// say what it meets, as Reschedule's did.
    private var blocksOnOverlap: Bool { !overlaps.isEmpty && appointment?.bookingID != nil }

    /// D278: the note still reads as the client wrote it on the page (no "Only you see it.").
    var noteIsByClient: Bool {
        guard let appointment, appointment.isNoteByClient else { return false }
        return AppointmentEditRules.storedNote(note) == appointment.privateNote
    }

    // MARK: - Loading

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        guard phase == .loading || phase == .notFound else { return }
        phase = .loading
        errorMessage = nil
        do {
            guard let found = try await appointments.appointment(id: appointmentID) else {
                phase = .notFound
                return
            }
            appointment = found
            note = found.privateNote ?? ""
            guard AppointmentEditRules.canEdit(found) else {
                phase = .closed
                return
            }
            services = ((try? await vault.repository?.services()) ?? []).filter { $0.isActive && !$0.isPackage }
            serviceID = services.contains { $0.id == found.serviceID } ? found.serviceID : nil
            optionIDs = (found.serviceOptions ?? []).map(\.optionID)
            showAddOns((try? await vault.repository?.addOns()) ?? [])
            addOnIDs = Set(found.addOns.map(\.addOnID))
            guestNames = AppointmentEditRules.guestFields(of: found)
            await loadPlans(of: found)
            await loadTime()
            let day: TimeInterval = 86_400
            nearby = (try? await appointments.appointments(
                in: DateInterval(start: found.startsAt.addingTimeInterval(-day), duration: 3 * day)
            )) ?? []
            phase = .editing
        } catch {
            errorMessage = String(interface: LocalizedStringResource(
                "appointmentEdit.error.load",
                defaultValue: "Couldn't open this appointment. Unlock your iPhone and try again."
            ))
            phase = .notFound
        }
    }

    // MARK: - Saving

    func save() {
        Task { await saveAsync() }
    }

    /// The rest first, so a new service's length is the one the move keeps; then the new time, if any. A visit only
    /// edited closes the sheet; a moved one shows "Moved." with the message to the client.
    @discardableResult
    func saveAsync() async -> Bool {
        guard canSave else { return false }
        isSaving = true
        saveErrorMessage = nil
        defer { isSaving = false }
        if changesDetails {
            guard await saveDetails(announces: !changesTime) else { return false }
        }
        if changesTime {
            guard let visit = await moveTime() else { return false }
            appointment = visit
            moved = visit
            return true
        }
        didSave = true
        return true
    }

    private func saveDetails(announces: Bool) async -> Bool {
        let change = change
        do {
            let saved = try await appointments.edit(id: appointmentID, now: now()) {
                AppointmentEditRules.edited($0, change: change)
            }
            // A manual visit whose sending had failed goes again, now with the new service.
            if saved.manualBookingSyncIssue != nil {
                clientLinks?.retryManualBooking(id: appointmentID, timeZoneID: timeZoneID, locale: locale)
            }
            // The sheet closes on save: the pill lands on the appointment beneath (W21). A new service on a link visit
            // reaches the booking site, which e-mails the client (`updateBookingByOwner`), so the pill says so.
            let tellsClient: Bool
            if let before = appointment, case .serviceChanged? = LinkVisitChange.change(from: before, to: saved) {
                tellsClient = true
            } else {
                tellsClient = false
            }
            if announces {
                toasts.showOnReturn(
                    tellsClient ? AgendaToast.savedClientTold : AgendaToast.saved, kind: tellsClient ? .sent : .done
                )
            }
            appointment = saved
            return true
        } catch AppointmentTransitions.Refusal.closed {
            phase = .closed
            return false
        } catch {
            saveErrorMessage = String(interface: LocalizedStringResource(
                "appointmentEdit.error.save",
                defaultValue: "We could not save your changes. Nothing was changed. Try again."
            ))
            return false
        }
    }

    /// Moves the visit to the chosen time through Reschedule's one owner of a move. Nil when it did not move: a visit
    /// closed meanwhile says so, any other failure is the sheet's notice with Try again.
    private func moveTime() async -> Appointment? {
        guard let time else { return nil }
        if await time.confirmAsync(), case .moved(let visit) = time.phase { return visit }
        if time.phase == .closed {
            phase = .closed
        } else {
            saveErrorMessage = time.saveErrorMessage
        }
        return nil
    }

    // MARK: - Add-ons and guests

    func toggleAddOn(_ id: UUID) {
        guard canChangeExtras else { return }
        if addOnIDs.contains(id) { addOnIDs.remove(id) } else { addOnIDs.insert(id) }
    }

    /// The add-ons as the pushed multiple choice list reads and writes them (D108).
    func setAddOns(_ ids: Set<UUID>) {
        guard canChangeExtras else { return }
        addOnIDs = ids.intersection(Set(availableAddOns.map(\.addOnID)))
    }

    /// "New service" on the pushed list: the service just created is offered and chosen.
    func serviceWasCreated(_ service: Service) {
        guard canChangeService, service.isActive else { return }
        if !services.contains(where: { $0.id == service.id }) { services.append(service) }
        chooseService(service.id, options: [])
    }

    /// Edit or Delete on the pushed service list (PICK-2): reads her active services again. A chosen service that is
    /// gone or switched off goes back to the visit's own (nil), which the list offers by its name.
    func servicesDidChange() async {
        guard canChangeService, let loaded = try? await vault.repository?.services() else { return }
        services = loaded.filter { $0.isActive && !$0.isPackage }
        if !services.contains(where: { $0.id == serviceID }) { chooseService(nil, options: []) }
    }

    /// "New add-on" on the pushed list: the add-on just created is offered and added to the visit.
    func addOnWasCreated(_ addOn: AddOn) {
        guard canChangeExtras, addOn.isOffered else { return }
        if !offeredAddOns.contains(where: { $0.id == addOn.id }) { offeredAddOns.append(addOn) }
        addOnIDs.insert(addOn.id)
    }

    /// Edit or Delete on the pushed add-on list (PICK-2): reads her add-ons again. One that is gone or switched off
    /// leaves the list and the edit, unless the visit was booked with it: deleting it from her list never changes a
    /// visit, so it stays as it was booked.
    func addOnsDidChange() async {
        guard appointment != nil, let loaded = try? await vault.repository?.addOns() else { return }
        showAddOns(loaded)
        addOnIDs.formIntersection(availableAddOns.map(\.addOnID))
    }

    /// The add-ons she offers, in her order.
    private func showAddOns(_ all: [AddOn]) {
        offeredAddOns = all.filter(\.isOffered).sorted { ($0.position, $0.name) < ($1.position, $1.name) }
    }

    func addGuest() {
        guard canAddGuest else { return }
        guestNames.append("")
    }

    func renameGuest(_ name: String, at index: Int) {
        guard guestNames.indices.contains(index) else { return }
        guestNames[index] = name
    }

    func removeGuest(at index: Int) {
        guard canChangeExtras, guestNames.indices.contains(index) else { return }
        guestNames.remove(at: index)
    }

    // MARK: - Plan

    /// The session this visit is in `choice`: its own place when it already counts there, else the next one.
    func session(in choice: SessionPlanChoice) -> Int {
        choice.progress.sessionNumber(ofAppointment: appointmentID) ?? choice.nextSession
    }

    /// Reads the client's plans. A plan that cannot be read hides the picker; the edit never depends on it.
    private func loadPlans(of visit: Appointment) async {
        guard let repository = vault.repository,
              let plans = try? await repository.sessionPlans(for: visit.clientID), !plans.isEmpty else {
            planChoices = []
            return
        }
        let visits = (try? await repository.appointments(for: visit.clientID)) ?? [visit]
        let marks = ((try? await repository.recordMarks()) ?? []).filter { $0.clientID == visit.clientID }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: timeZoneID) ?? .current
        planChoices = SessionPlanChoice.choices(
            plans: plans, appointments: visits, marks: marks, keeping: visit.sessionPlanID, calendar: calendar
        )
        let linked = planChoices.contains { $0.id == visit.sessionPlanID } ? visit.sessionPlanID : nil
        sessionPlanID = linked
        loadedPlanID = linked
    }
}
