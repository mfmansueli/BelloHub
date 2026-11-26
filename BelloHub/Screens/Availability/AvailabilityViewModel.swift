//
//  AvailabilityViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the Availability screen (6.5): her weekly hours, breaks, the time between clients and days off.
/// Reads and writes go through `BookingSetupService`. Every change is saved as she makes it ("changes apply right
/// away"); the rules behind each change are `AvailabilityEditor`'s, so this class only sequences them. A change that
/// would leave booked visits outside her hours waits for her answer first (`pendingChange`, SET-06).
@MainActor
@Observable
final class AvailabilityViewModel {
    /// A change that leaves booked visits outside her new hours, not saved yet: she sees the visits, can move each one,
    /// and then saves her hours (the visits stay booked) or keeps the ones she has.
    struct PendingChange: Identifiable, Equatable {
        let id = UUID()
        let settings: AvailabilitySettings
        var visits: [Appointment]
    }

    /// What the screen shows. A copy of the service's settings that a change updates at once, so a switch does not snap
    /// back while the write runs; a failed write puts the service's copy back.
    private(set) var settings: AvailabilitySettings
    private(set) var isStarter: Bool
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    /// Her hours could not be read; the screen shows this with a retry.
    private(set) var errorMessage: String?
    /// A change could not be saved; the screen shows it above the list and the list stays as it was.
    private(set) var saveErrorMessage: String?
    private(set) var pendingChange: PendingChange?
    /// The names of the clients of `pendingChange`'s visits.
    private(set) var clientNames: [UUID: String] = [:]

    let timeZoneID: String
    private let service: BookingSetupService
    /// Her agenda, for the visits a change leaves out; nil (previews) skips the check.
    private let appointments: AppointmentService?
    private let vault: VaultService?
    private let now: @Sendable () -> Date
    /// The stretches a day had before she switched it off, so switching it back on restores them.
    private var remembered: [AvailabilityRule] = []

    init(
        service: BookingSetupService, timeZoneID: String, appointments: AppointmentService? = nil,
        vault: VaultService? = nil, now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.service = service
        self.appointments = appointments
        self.vault = vault
        self.timeZoneID = timeZoneID
        self.now = now
        settings = service.availability
        isStarter = service.isStarterAvailability
    }

    // MARK: - Reading

    /// Whether to draw placeholder rows: the first read is running and nothing is known yet.
    var showsSkeleton: Bool { isLoading && !hasLoaded }

    var upcomingDaysOff: [DayOff] { AvailabilityEditor.upcomingDaysOff(settings, now: now()) }

    var sortedBreaks: [(index: Int, rule: BreakRule)] { AvailabilityEditor.sortedBreaks(settings) }

    var canAddBreak: Bool { settings.breaks.count < AvailabilityEditor.maxBreaks }

    // MARK: - Loading

    /// Entry point for appearing and retrying; `loadAsync()` is what tests await.
    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
            hasLoaded = true
        }
        do {
            try await service.load(timeZoneID: timeZoneID)
            adoptService()
        } catch {
            errorMessage = String(interface: LocalizedStringResource(
                "availability.error.load",
                defaultValue: "We could not read your availability. Check that your iPhone is unlocked and try again."
            ))
        }
    }

    func dismissSaveError() {
        saveErrorMessage = nil
    }

    // MARK: - Editing

    func setDay(_ weekday: Int, open: Bool) async {
        if !open { remembered += AvailabilityEditor.stretches(for: weekday, in: settings) }
        await commit(AvailabilityEditor.setting(weekday, open: open, in: settings, restoring: remembered))
    }

    /// Saves the stretches of one day. Returns nil when saved, or why it was not.
    func saveStretches(of weekday: Int, _ drafts: [StretchDraft]) async -> AvailabilityIssue? {
        switch AvailabilityEditor.replacingStretches(of: weekday, with: drafts, in: settings) {
        case .failure(let issue): return issue
        case .success(let updated):
            await commit(updated)
            return nil
        }
    }

    /// Saves a break (a new one when `index` is nil). Returns nil when saved, or why it was not.
    func saveBreak(_ rule: BreakRule, at index: Int?, fallbackLabel: String) async -> AvailabilityIssue? {
        switch AvailabilityEditor.savingBreak(rule, at: index, fallbackLabel: fallbackLabel, in: settings) {
        case .failure(let issue): return issue
        case .success(let updated):
            await commit(updated)
            return nil
        }
    }

    func deleteBreak(at index: Int) async {
        await commit(AvailabilityEditor.removingBreak(at: index, from: settings))
    }

    func saveDayOff(_ dayOff: DayOff) async -> AvailabilityIssue? {
        switch AvailabilityEditor.savingDayOff(dayOff, now: now(), in: settings) {
        case .failure(let issue): return issue
        case .success(let updated):
            await commit(updated)
            return nil
        }
    }

    func deleteDayOff(id: UUID) async {
        await commit(AvailabilityEditor.removingDayOff(id: id, from: settings))
    }

    func setBuffer(_ minutes: Int) async {
        var updated = settings
        updated.bufferMinutes = minutes
        await commit(updated)
    }

    // MARK: - Visits outside the new hours

    /// Saves the waiting change; the visits it leaves out stay booked where they are.
    func confirmPendingChange() async {
        guard let pending = pendingChange else { return }
        pendingChange = nil
        await commit(pending.settings, checked: true)
    }

    /// Keeps her hours as they are.
    func discardPendingChange() {
        pendingChange = nil
    }

    /// Reads the visits again after she moved one, so the list shows only those still outside the new hours.
    func refreshPendingVisits() async {
        guard let pending = pendingChange, let visits = await visitsLeftOut(by: pending.settings) else { return }
        pendingChange?.visits = visits
    }

    func clientName(of visit: Appointment) -> String {
        clientNames[visit.clientID] ?? ""
    }

    // MARK: - Private

    /// Shows `updated` at once, writes it, and goes back to what is stored if the write fails. A change that leaves
    /// booked visits outside her hours is held in `pendingChange` instead, unless she already said yes (`checked`).
    private func commit(_ updated: AvailabilitySettings, checked: Bool = false) async {
        guard updated != settings else { return }
        if !checked, let visits = await visitsLeftOut(by: updated), !visits.isEmpty {
            pendingChange = PendingChange(settings: updated, visits: visits)
            return
        }
        settings = updated
        isStarter = false
        saveErrorMessage = nil
        do {
            try await service.saveAvailability(updated)
        } catch {
            adoptService()
            saveErrorMessage = String(interface: LocalizedStringResource(
                "bookingSetup.error.save",
                defaultValue: "We could not save this change. Check that your iPhone has space and try again."
            ))
        }
    }

    /// The visits still to come that `updated` leaves outside her hours; nil when the agenda cannot be read, so the
    /// change is saved as before rather than blocked.
    private func visitsLeftOut(by updated: AvailabilitySettings) async -> [Appointment]? {
        guard let appointments else { return nil }
        let moment = now()
        guard let ahead = try? await appointments.appointments(in: DateInterval(start: moment, end: .distantFuture))
        else { return nil }
        let visits = AvailabilityConflicts.leftOut(ahead, old: settings, new: updated, now: moment)
        if !visits.isEmpty, let repository = vault?.repository {
            for id in Set(visits.map(\.clientID)) where clientNames[id] == nil {
                clientNames[id] = (try? await repository.client(id: id))?.name
            }
        }
        return visits
    }

    private func adoptService() {
        settings = service.availability
        isStarter = service.isStarterAvailability
    }
}
