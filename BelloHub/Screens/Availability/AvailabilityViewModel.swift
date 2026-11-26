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
    /// The last change could not be saved (or its booked visits could not be checked): the sheet that asked for it
    /// stays open, and the toast on it offers Try again.
    private(set) var lastSaveFailed = false

    let timeZoneID: String
    private let service: BookingSetupService
    /// Her agenda, for the visits a change leaves out; nil (previews) skips the check.
    private let appointments: AppointmentService?
    private let vault: VaultService?
    /// What she just did, said once (docs/plans/toasts.md S06-S15); nil in previews and in tests that do not look.
    private let toasts: ToastService?
    private let now: @Sendable () -> Date
    /// The stretches a day had before she switched it off, so switching it back on restores them.
    private var remembered: [AvailabilityRule] = []

    init(
        service: BookingSetupService, timeZoneID: String, appointments: AppointmentService? = nil,
        vault: VaultService? = nil, toasts: ToastService? = nil, now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.service = service
        self.appointments = appointments
        self.vault = vault
        self.toasts = toasts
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
            if await commit(updated) == .saved { toasts?.showOnReturn(AvailabilityToast.hoursSaved.message) }
            return nil
        }
    }

    /// Saves a break (a new one when `index` is nil). Returns nil when saved, or why it was not.
    func saveBreak(_ rule: BreakRule, at index: Int?, fallbackLabel: String) async -> AvailabilityIssue? {
        switch AvailabilityEditor.savingBreak(rule, at: index, fallbackLabel: fallbackLabel, in: settings) {
        case .failure(let issue): return issue
        case .success(let updated):
            if await commit(updated) == .saved { toasts?.showOnReturn(AvailabilityToast.breakSaved.message) }
            return nil
        }
    }

    /// Deletes a break from its sheet, which asks nothing first: the toast offers Undo, which puts it back in its place.
    func deleteBreak(at index: Int) async {
        guard settings.breaks.indices.contains(index) else { return }
        let removed = settings.breaks[index]
        guard await commit(AvailabilityEditor.removingBreak(at: index, from: settings)) == .saved else { return }
        toasts?.showOnReturn(AvailabilityToast.breakDeleted.message, action: ToastAction(.undo) { [weak self] in
            guard let self else { return }
            Task { await self.restoreBreak(removed, at: index) }
        })
    }

    /// Undo of `deleteBreak`: the same break, back at its place in the list.
    func restoreBreak(_ rule: BreakRule, at index: Int) async {
        await commit(AvailabilityEditor.restoringBreak(rule, at: index, in: settings))
    }

    func saveDayOff(_ dayOff: DayOff) async -> AvailabilityIssue? {
        switch AvailabilityEditor.savingDayOff(dayOff, now: now(), in: settings) {
        case .failure(let issue): return issue
        case .success(let updated):
            if await commit(updated) == .saved { toasts?.showOnReturn(AvailabilityToast.dayOffSaved.message) }
            return nil
        }
    }

    /// Deletes a day off. From its sheet nothing was asked first, so the toast offers Undo (`offersUndo`); the swipe
    /// asked for her yes, so it only says it is done (toasts.md S11, S12).
    func deleteDayOff(id: UUID, offersUndo: Bool = false) async {
        guard let removed = settings.daysOff.first(where: { $0.id == id }) else { return }
        guard await commit(AvailabilityEditor.removingDayOff(id: id, from: settings)) == .saved else { return }
        let undo = offersUndo
            ? ToastAction(.undo) { [weak self] in
                guard let self else { return }
                Task { await self.restoreDayOff(removed) }
            }
            : nil
        toasts?.showOnReturn(AvailabilityToast.dayOffDeleted.message, action: undo)
    }

    /// Undo of `deleteDayOff`: the same day off (same id), saved again.
    func restoreDayOff(_ dayOff: DayOff) async {
        guard case .success(let updated) = AvailabilityEditor.savingDayOff(dayOff, now: now(), in: settings) else {
            return
        }
        await commit(updated)
    }

    func setBuffer(_ minutes: Int) async {
        var updated = settings
        updated.bufferMinutes = minutes
        await commit(updated)
    }

    // MARK: - Visits outside the new hours

    /// Saves the waiting change; the visits it leaves out stay booked where they are. Returns whether it was saved:
    /// when not, the change stays waiting and the review sheet stays open (it used to close as if saved, S13).
    @discardableResult
    func confirmPendingChange() async -> Bool {
        guard let pending = pendingChange else { return false }
        let saved = await commit(pending.settings, checked: true, quiet: true) == .saved
        if saved {
            pendingChange = nil
            toasts?.showOnReturn(AvailabilityToast.hoursSavedVisitsStay.message)
        } else if let toasts {
            toasts.show(AvailabilityToast.hoursNotSaved.message, kind: .problem)
        }
        return saved
    }

    /// Keeps her hours as they are.
    func discardPendingChange() {
        pendingChange = nil
    }

    /// Reads the visits again after she moved one, so the list shows only those still outside the new hours.
    func refreshPendingVisits() async {
        guard let pending = pendingChange, let visits = try? await visitsLeftOut(by: pending.settings) else { return }
        pendingChange?.visits = visits
    }

    func clientName(of visit: Appointment) -> String {
        clientNames[visit.clientID] ?? ""
    }

    // MARK: - Private

    /// What came of a change.
    enum CommitOutcome: Equatable {
        case saved
        /// It leaves booked visits outside her hours and waits for her answer (`pendingChange`).
        case held
        case failed
        case unchanged
    }

    /// Shows `updated` at once, writes it, and goes back to what is stored if the write fails. A change that leaves
    /// booked visits outside her hours is held in `pendingChange` instead, unless she already said yes (`checked`).
    /// A failure is a problem toast whose Try again applies the same change again (the top notice when there is no
    /// toast service); `quiet` leaves the words to the caller.
    @discardableResult
    private func commit(
        _ updated: AvailabilitySettings, checked: Bool = false, quiet: Bool = false
    ) async -> CommitOutcome {
        guard updated != settings else { return .unchanged }
        lastSaveFailed = false
        if !checked {
            do {
                let visits = try await visitsLeftOut(by: updated)
                if !visits.isEmpty {
                    pendingChange = PendingChange(settings: updated, visits: visits)
                    return .held
                }
            } catch {
                // S15: an unreadable agenda used to skip the review and save. Saving blind could leave booked visits
                // outside her hours without her knowing, so the change waits until the check can run.
                lastSaveFailed = true
                report(AvailabilityToast.visitsUnchecked.message) { [weak self] in
                    _ = await self?.commit(updated)
                }
                return .failed
            }
        }
        settings = updated
        isStarter = false
        saveErrorMessage = nil
        do {
            try await service.saveAvailability(updated)
            return .saved
        } catch {
            adoptService()
            lastSaveFailed = true
            if !quiet {
                report(SettingsToastText.saveFailed) { [weak self] in
                    _ = await self?.commit(updated, checked: checked)
                }
            }
            return .failed
        }
    }

    /// A failed change: the problem toast with Try again, or the top notice in previews and older tests.
    private func report(_ message: String, retry: @escaping @MainActor () async -> Void) {
        if let toasts {
            toasts.show(message, kind: .problem, action: ToastAction(.tryAgain) { Task { await retry() } })
        } else {
            saveErrorMessage = message == SettingsToastText.saveFailed
                ? String(interface: LocalizedStringResource(
                    "bookingSetup.error.save",
                    defaultValue: "We could not save this change. Check that your iPhone has space and try again."
                ))
                : message
        }
    }

    /// The visits still to come that `updated` leaves outside her hours; none without an agenda (previews). Throws when
    /// the agenda cannot be read.
    private func visitsLeftOut(by updated: AvailabilitySettings) async throws -> [Appointment] {
        guard let appointments else { return [] }
        let moment = now()
        let ahead = try await appointments.appointments(in: DateInterval(start: moment, end: .distantFuture))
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
