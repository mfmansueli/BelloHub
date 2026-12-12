//
//  AppointmentViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the visit's detail (3.2). It watches the calendar for this visit and rebuilds the screen when
/// it changes (a sheet cancelled it, the client confirmed), and reads what the vault says about the client for the
/// checklist. Every change goes through `AppointmentService`; "Mark as completed" is the only one it makes itself, the
/// others open their sheets.
@MainActor
@Observable
final class AppointmentViewModel {
    let appointmentID: UUID
    private(set) var visit: VisitContext?
    private(set) var checklist: PreVisitChecklist?
    /// What counts against the client now, for the no-show history row; nil until the policy is read.
    private(set) var noShow: NoShowStatus?
    private(set) var business: AgendaBusinessContext
    private(set) var isLoading = true
    /// The visit, or its client, no longer exists.
    private(set) var isMissing = false
    private(set) var errorMessage: String?
    /// A change could not be saved; the screen says so and the visit is as it was.
    /// CV-AN4: the action that did not save, said in one notice with Try again (never a system alert).
    private(set) var failedAction: AppointmentFailedAction?
    private(set) var isWorking = false
    /// This appointment's record, if one was made (matched by `appointmentID` only).
    private(set) var record: TreatmentRecord?
    /// The client's latest finalized visit before this appointment, for the summary card.
    private(set) var previousVisit: VisitSummary?
    /// "Mark as completed" worked and the visit has no record yet: the screen offers "Register now" or "Later".
    var offersToRegister = false
    private var thumbnails: [UUID: Data] = [:]

    private let appointments: AppointmentService
    private let vault: VaultService
    private let profile: ProfileService
    private let setup: BookingSetupService
    private let catalogProvider: any HealthFormCatalogProviding
    private let toasts: ToastService
    private let phone: any PhoneLaunching
    private let mapApps: any MapAppsOpening
    let now: @Sendable () -> Date
    private let listener = TaskBag()
    private var isReloading = false
    private var needsReload = false

    init(
        appointmentID: UUID, appointments: AppointmentService, vault: VaultService, profile: ProfileService,
        setup: BookingSetupService, catalogProvider: any HealthFormCatalogProviding = BundleHealthFormCatalogProvider(),
        toasts: ToastService = ToastService(), phone: any PhoneLaunching = PhoneLauncher(),
        mapApps: any MapAppsOpening = MapAppsManager(), now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.phone = phone
        self.mapApps = mapApps
        self.appointmentID = appointmentID
        self.appointments = appointments
        self.vault = vault
        self.profile = profile
        self.setup = setup
        self.catalogProvider = catalogProvider
        self.toasts = toasts
        self.now = now
        business = AgendaBusinessContext(profile: profile.profile)
    }

    // MARK: - Derived

    var recordState: AppointmentRecordState { .of(record) }

    var layout: AppointmentActionLayout? {
        visit.map { AppointmentActionRules.layout(for: $0.appointment, record: recordState, now: now()) }
    }

    /// The visit form for this appointment. If a record already exists the flow opens it, so this never makes a
    /// second record.
    var visitFlowRequest: TreatmentFlowRequest? {
        visit.map {
            TreatmentFlowRequest(clientID: $0.client.id, appointmentID: $0.appointment.id,
                                 serviceID: $0.appointment.serviceID, recordID: record?.id)
        }
    }

    func thumbnail(for photo: Photo) async -> Data? {
        if let cached = thumbnails[photo.id] { return cached }
        guard let repository = vault.repository,
              let data = try? await repository.photoThumbnail(id: photo.id) else { return nil }
        thumbnails[photo.id] = data
        return data
    }

    /// The visits before this one, for what to read before it (`BeforeVisitSummary`).
    var visitsBefore: BeforeVisitSummary.Visits {
        BeforeVisitSummary.Visits(previousVisit: previousVisit, lastBooking: checklist?.lastVisit)
    }

    /// The visit form for an earlier visit with nothing written.
    func recordRequest(for appointment: Appointment) -> TreatmentFlowRequest {
        TreatmentFlowRequest(
            clientID: appointment.clientID, appointmentID: appointment.id, serviceID: appointment.serviceID
        )
    }

    var reminder: AppointmentReminder {
        visit.map {
            AppointmentReminder.make(for: $0.appointment, client: $0.client, now: now(), calendar: business.calendar)
        } ?? .notSent
    }

    /// The history row is worth showing: she missed this one, or the client has something counting.
    var showsNoShowHistory: Bool {
        guard let visit else { return false }
        return visit.appointment.status == .noShow || (noShow?.counted ?? 0) > 0
    }

    // MARK: - Listening

    /// Starts watching the calendar. Safe to call again: a running watch is kept.
    func startListening() {
        guard listener.isEmpty else { return }
        listener.add([Task { [weak self, appointments] in
            await self?.reload()
            for await _ in appointments.stream(in: DateInterval(start: .distantPast, end: .distantFuture)) {
                guard let self, !Task.isCancelled else { return }
                await self.reload()
            }
        }])
    }

    func stopListening() {
        listener.cancelAll()
        visit = nil
        checklist = nil
        noShow = nil
        isLoading = true
        isMissing = false
        errorMessage = nil
        failedAction = nil
    }

    // MARK: - Actions

    /// Fire-and-forget entry point for the retry button.
    func refresh() {
        Task { await refreshAsync() }
    }

    /// For `.refreshable`.
    func refreshAsync() async {
        await reload()
    }

    func complete() {
        Task { await completeAsync() }
    }

    func completeAsync() async {
        guard !isWorking, let visit, AppointmentActionRules.layout(for: visit.appointment, now: now()).all
            .contains(.complete) else { return }
        isWorking = true
        defer { isWorking = false }
        do {
            let changed = try await appointments.complete(id: appointmentID, now: now())
            self.visit = VisitContext(appointment: changed, client: visit.client)
            failedAction = nil
            // Closing the booking never requires a record; she is only offered to write it now. With one, the chip
            // and the undo link show it in place: VoiceOver hears it (W13).
            offersToRegister = record == nil
            if record != nil { toasts.announce(AgendaToast.markedCompleted, haptic: true) }
        } catch {
            failedAction = .complete
        }
    }

    /// Undoes the close she just made (completed, no-show, cancelled): the visit holds its time again. For a no-show
    /// from her link the server's count forgets the mark (through `AppointmentService`).
    func reopen() {
        Task { await reopenAsync() }
    }

    func reopenAsync() async {
        guard !isWorking, let visit else { return }
        // The link was on screen when its time ran out (the screen sat open): say why nothing happened, and the
        // rebuilt screen drops the link.
        guard AppointmentTransitions.canReopen(visit.appointment, now: now()) else {
            toasts.show(AgendaToast.undoTooLate, kind: .problem)
            self.visit = visit
            return
        }
        isWorking = true
        defer { isWorking = false }
        do {
            let changed = try await appointments.reopen(id: appointmentID, now: now())
            self.visit = VisitContext(appointment: changed, client: visit.client)
            offersToRegister = false
            failedAction = nil
            announceReopened(from: visit.appointment)
        } catch AppointmentTransitions.Refusal.closed {
            toasts.show(AgendaToast.undoTooLate, kind: .problem)
        } catch {
            failedAction = .reopen
        }
    }

    /// W15: the chip shows the visit booked again. Undoing her cancel of a link visit restores the booking and the
    /// server e-mails the client, so that one gets a pill that says so; the rest are said to VoiceOver only.
    private func announceReopened(from closed: Appointment) {
        if closed.status == .cancelled, closed.bookingID != nil {
            toasts.show(AgendaToast.reopenedClientTold, kind: .sent)
        } else {
            toasts.announce(AgendaToast.reopened, haptic: true)
        }
    }

    /// She says she sent the reminder herself (routine-a item 6): kept on the visit as her statement.
    func markReminderSent() {
        Task {
            do {
                let changed = try await appointments.markReminderSentByHer(id: appointmentID, now: now())
                if let visit { self.visit = VisitContext(appointment: changed, client: visit.client) }
                failedAction = nil
                toasts.announce(AgendaToast.markedSent, haptic: true)
            } catch {
                failedAction = .reminderSent
            }
        }
    }

    /// "She confirmed" (D62-8, WORK-08): the client said yes to her on WhatsApp or in person. For a visit from her link
    /// the server hears it through the queue (`AppointmentService.markClientConfirmed`).
    func markClientConfirmed() {
        Task { await markClientConfirmedAsync() }
    }

    func markClientConfirmedAsync() async {
        do {
            let changed = try await appointments.markClientConfirmed(id: appointmentID, now: now())
            if let visit { self.visit = VisitContext(appointment: changed, client: visit.client) }
            failedAction = nil
            toasts.announce(AgendaToast.markedConfirmed, haptic: true)
        } catch {
            failedAction = .confirmed
        }
    }

    /// She keeps the visit at the time the booking site holds after it refused her move (CALENDAR-APPOINTMENTS-07).
    func keepCurrentTime() {
        Task { await keepCurrentTimeAsync() }
    }

    func keepCurrentTimeAsync() async {
        do {
            try await appointments.dismissMoveRefusal(id: appointmentID)
            if let visit {
                var kept = visit.appointment
                kept.moveRefusal = nil
                self.visit = VisitContext(appointment: kept, client: visit.client)
            }
            failedAction = nil
            // The notice leaves the screen: the pill says what stayed (W18).
            toasts.show(AgendaToast.keptTime)
        } catch {
            failedAction = .keepTime
        }
    }

    // MARK: - Private

    /// One reload at a time; a change that arrives while one runs asks for exactly one more.
    private func reload() async {
        if isReloading {
            needsReload = true
            return
        }
        isReloading = true
        defer { isReloading = false }
        repeat {
            needsReload = false
            await performReload()
        } while needsReload
    }

    private func performReload() async {
        business = AgendaBusinessContext(profile: profile.profile)
        let reader = VisitReader(appointments: appointments, vault: vault)
        do {
            guard let loaded = try await reader.visit(id: appointmentID) else {
                visit = nil
                isMissing = true
                isLoading = false
                return
            }
            if !setup.hasLoaded { try? await setup.load(timeZoneID: business.timeZone.identifier) }
            let preVisit = PreVisitReader(
                vault: vault, localization: business.localization, catalogProvider: catalogProvider
            )
            let current = now()
            checklist = try await preVisit.checklist(for: loaded, now: current, calendar: business.calendar)
            let history = try await reader.history(of: loaded.client.id)
            noShow = NoShowEvaluator.status(
                policy: setup.setup.noShow, client: loaded.client, appointments: history, now: current,
                calendar: business.calendar
            )
            try await loadRecords(for: loaded, appointments: history)
            visit = loaded
            isMissing = false
            errorMessage = nil
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = String(interface: LocalizedStringResource("appointment.error.load"))
        }
    }

    /// This appointment's record and the client's previous visit, both by stored links.
    private func loadRecords(for loaded: VisitContext, appointments history: [Appointment]) async throws {
        guard let repository = vault.repository else { return }
        let found = try await AppointmentRecordsReader(repository: repository).records(
            for: loaded, appointments: history, now: now(),
            list: business.formatters(displayLocale: InterfaceLocale.current).list
        )
        record = found.record
        previousVisit = found.previousVisit
    }
}

// MARK: - Try again and calling

extension AppointmentViewModel {
    /// "Try again" on the notice: the same action once more.
    func retryFailedAction() {
        guard let failedAction else { return }
        switch failedAction {
        case .complete: complete()
        case .reopen: reopen()
        case .reminderSent: markReminderSent()
        case .confirmed: markClientConfirmed()
        case .keepTime: keepCurrentTime()
        }
    }

    /// D176: the reminder was not sent in time; Call is the quickest way left before the visit.
    func callClient() {
        guard let number = visit?.client.phoneE164 else { return }
        Task { _ = await phone.call(number) }
    }

    // MARK: - Home visit address (D236)

    /// The map apps "Open in Maps" offers: Apple Maps, then Google Maps and Waze when they are on this iPhone.
    var mapChoices: [MapApp] {
        MapApp.offered { mapApps.isInstalled($0) }
    }

    /// Opens `app` on the visit's address; nothing to say when it did not open (the menu offers only what is here).
    func openMap(_ app: MapApp, address: VisitAddress) {
        guard let url = app.url(for: address.mapQuery) else { return }
        Task { _ = await mapApps.open(url) }
    }
}
