//
//  EditAppointmentViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the Edit appointment sheet (D62-7, WORK-07): the service, the add-ons and the guests (on a
/// visit the booking site knows they reach it through `updateBookingByOwner`) and her private note. The rules are
/// `AppointmentEditRules`; the time is changed in Reschedule.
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
    var serviceID: UUID?
    var note = ""
    /// The add-ons she can tick: the ones she offers, plus any the visit has that she no longer offers.
    private(set) var availableAddOns: [AppointmentAddOn] = []
    private(set) var addOnIDs: Set<UUID> = []
    /// One field per guest; a name is optional (D48).
    private(set) var guestNames: [String] = []
    private(set) var isSaving = false
    private(set) var didSave = false
    private(set) var errorMessage: String?
    private(set) var saveErrorMessage: String?
    /// The visits around this one, for "runs into another visit".
    private var nearby: [Appointment] = []

    let appointmentID: UUID
    private let appointments: AppointmentService
    private let vault: VaultService
    private let clientLinks: ClientLinkService?
    private let timeZoneID: String
    private let locale: String?
    private let now: @Sendable () -> Date

    init(
        appointmentID: UUID, appointments: AppointmentService, vault: VaultService,
        clientLinks: ClientLinkService? = nil, timeZoneID: String = TimeZone.current.identifier,
        locale: String? = nil, now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.appointmentID = appointmentID
        self.appointments = appointments
        self.vault = vault
        self.clientLinks = clientLinks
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

    private var change: AppointmentEditRules.Change {
        AppointmentEditRules.Change(
            service: chosenService, addOns: availableAddOns.filter { addOnIDs.contains($0.addOnID) },
            guests: guestNames, note: note
        )
    }

    /// What would be stored.
    var preview: Appointment? {
        appointment.map { AppointmentEditRules.edited($0, change: change) }
    }

    /// The visits the chosen service now runs into.
    var overlaps: [Appointment] {
        preview.map { AppointmentEditRules.overlaps($0, among: nearby) } ?? []
    }

    var hasChanges: Bool {
        guard let appointment else { return false }
        return AppointmentEditRules.changes(appointment, change: change)
    }

    var canSave: Bool {
        phase == .editing && hasChanges && overlaps.isEmpty && !isSaving
            && !VisitDuration.exceedsMaximum(preview?.totalMinutes ?? 0)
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
            services = ((try? await vault.repository?.services()) ?? []).filter(\.isActive)
            serviceID = services.contains { $0.id == found.serviceID } ? found.serviceID : nil
            let offered = ((try? await vault.repository?.addOns()) ?? []).filter(\.isOffered)
                .sorted { ($0.position, $0.name) < ($1.position, $1.name) }
                .map { AppointmentAddOn(addOnID: $0.id, name: $0.name, minutes: $0.minutes) }
            availableAddOns = offered + found.addOns.filter { booked in
                !offered.contains { $0.addOnID == booked.addOnID }
            }
            addOnIDs = Set(found.addOns.map(\.addOnID))
            guestNames = AppointmentEditRules.guestFields(of: found)
            let day: TimeInterval = 86_400
            nearby = (try? await appointments.appointments(
                in: DateInterval(start: found.startsAt.addingTimeInterval(-day), duration: 3 * day)
            )) ?? []
            phase = .editing
        } catch {
            errorMessage = String(interface: LocalizedStringResource(
                "appointmentEdit.error.load",
                defaultValue: "We could not read this appointment. Check that your iPhone is unlocked and try again."
            ))
            phase = .notFound
        }
    }

    // MARK: - Saving

    func save() {
        Task { await saveAsync() }
    }

    @discardableResult
    func saveAsync() async -> Bool {
        guard canSave else { return false }
        isSaving = true
        saveErrorMessage = nil
        defer { isSaving = false }
        let change = change
        do {
            let saved = try await appointments.edit(id: appointmentID, now: now()) {
                AppointmentEditRules.edited($0, change: change)
            }
            // A manual visit whose sending had failed goes again, now with the new service.
            if saved.manualBookingSyncIssue != nil {
                clientLinks?.retryManualBooking(id: appointmentID, timeZoneID: timeZoneID, locale: locale)
            }
            appointment = saved
            didSave = true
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

    func dismissSaveError() {
        saveErrorMessage = nil
    }

    // MARK: - Add-ons and guests

    func toggleAddOn(_ id: UUID) {
        guard canChangeExtras else { return }
        if addOnIDs.contains(id) { addOnIDs.remove(id) } else { addOnIDs.insert(id) }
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
}
