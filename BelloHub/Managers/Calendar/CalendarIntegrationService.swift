//
//  CalendarIntegrationService.swift
//  BelloHub
//

import Foundation
import Observation

/// Apple Calendar on and off (7.6), and the write-through of her visits into a "Bello Hub" calendar on this iPhone.
/// "Connected" means she switched it on **and** the iPhone allows writing; the switch is remembered in `UserDefaults`
/// (a preference, not client data).
///
/// The calendar is a mirror of the vault, never a source: while she is signed in and unlocked it watches her visits
/// (`startListening` / `stopListening`) and, after every change, asks `CalendarEventPlanner` what differs and hands
/// that to the writer. It needs full access, because a mirror has to read back what it wrote; with write-only access
/// the switch stays on but nothing is written. Switching it off or signing out removes the "Bello Hub" calendar.
@MainActor
@Observable
final class CalendarIntegrationService {
    /// What switching on came to, so the screen can say it (toasts.md S35).
    enum ConnectOutcome: Equatable, Sendable {
        /// On, and her visits were written (or there was nothing to write).
        case connected
        /// The iPhone does not allow it: the switch stays off and the row points to Settings.
        case notAllowed
        /// On, but the calendar refused the write; the next change in her calendar tries again.
        case notWritten
    }

    private(set) var access: CalendarAccessStatus
    private(set) var isEnabled: Bool

    @ObservationIgnored private let provider: any CalendarAccessProviding
    @ObservationIgnored private let writer: any CalendarEventWriting
    @ObservationIgnored private let appointments: AppointmentService?
    @ObservationIgnored private let vault: VaultService?
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let now: @Sendable () -> Date
    @ObservationIgnored private let listeners = TaskBag()
    @ObservationIgnored private var isSyncing = false
    @ObservationIgnored private var needsAnother = false

    /// `appointments` and `vault` are the visits to mirror; without them (the Integrations screen's tests and previews)
    /// only the switch and the access are handled.
    init(
        provider: any CalendarAccessProviding = EventKitCalendarAccess(),
        writer: any CalendarEventWriting = EventKitCalendarWriter(),
        appointments: AppointmentService? = nil, vault: VaultService? = nil, defaults: UserDefaults = .standard,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.provider = provider
        self.writer = writer
        self.appointments = appointments
        self.vault = vault
        self.defaults = defaults
        self.now = now
        access = provider.status()
        isEnabled = defaults.bool(forKey: DefaultsKey.appleCalendarEnabled)
    }

    var isConnected: Bool { isEnabled && access.canWrite }

    func refresh() {
        access = provider.status()
    }

    // MARK: - Switch

    /// Switches the sync on: asks the iPhone first when it never did, then writes her visits. The outcome tells a
    /// refusal from a write that failed, which used to pass in silence.
    @discardableResult
    func connect() async -> ConnectOutcome {
        if access == .notDetermined { access = await provider.requestFullAccess() }
        guard access.canWrite else {
            isEnabled = false
            return .notAllowed
        }
        isEnabled = true
        defaults.set(true, forKey: DefaultsKey.appleCalendarEnabled)
        let written = await sync()
        // Switching off stopped the watch (`removeMirror`); switching on again resumes it without a relaunch.
        startListening()
        return written ? .connected : .notWritten
    }

    /// Switches the sync off and takes the "Bello Hub" calendar away. Returns false when the calendar could not be
    /// removed (the switch stays off; she can delete it in Calendar, or switch on and off again).
    @discardableResult
    func disconnect() async -> Bool {
        isEnabled = false
        defaults.set(false, forKey: DefaultsKey.appleCalendarEnabled)
        return await removeMirror()
    }

    // MARK: - Write-through

    /// Starts watching her visits. Safe to call again: it restarts what runs.
    func startListening() {
        stopListening()
        guard let appointments else { return }
        let visits = appointments.stream(in: CalendarEventPlanner.window(now: now()))
        listeners.add([
            Task { [weak self] in
                for await _ in visits {
                    guard let self, !Task.isCancelled else { return }
                    await sync()
                }
            }
        ])
    }

    /// Stops watching. The events stay (a locked phone still shows her day); `removeMirror()` takes them away.
    func stopListening() {
        listeners.cancelAll()
    }

    /// Brings the "Bello Hub" calendar in line with her visits. A call while one runs asks for one more pass after
    /// it, so two quick changes never leave the older state in the calendar. Returns whether the last pass it ran
    /// left the calendar in line; a call folded into a running pass returns true, as that pass reports its own.
    @discardableResult
    func sync() async -> Bool {
        if isSyncing {
            needsAnother = true
            return true
        }
        isSyncing = true
        defer { isSyncing = false }
        var inLine = true
        repeat {
            needsAnother = false
            inLine = await syncOnce()
        } while needsAnother
        return inLine
    }

    /// Removes the "Bello Hub" calendar and its events (switched off, signed out, account deleted). Returns false
    /// when the calendar refused: it stays until the next removal, and she can delete it in Calendar.
    @discardableResult
    func removeMirror() async -> Bool {
        stopListening()
        do {
            try await writer.removeCalendar()
            return true
        } catch {
            return false
        }
    }

    // MARK: - Private

    /// False only when the vault or the calendar refused; nothing to write (off, no full access, locked) is true.
    private func syncOnce() async -> Bool {
        refresh()
        // Full access only: a mirror must read back what it wrote, or every pass would add the visits again.
        guard isEnabled, access == .full, let appointments, let repository = vault?.repository else { return true }
        let window = CalendarEventPlanner.window(now: now())
        do {
            let visits = try await appointments.appointments(in: window)
            let names = Dictionary(
                try await repository.allClients().map { ($0.id, $0.name) }, uniquingKeysWith: { first, _ in first }
            )
            let drafts = CalendarEventPlanner.drafts(
                appointments: visits, clientNames: names,
                showsNames: !NotificationSettingsService.hidesNames(in: defaults),
                genericTitle: String(interface: LocalizedStringResource("integrations.apple.eventTitle"))
            )
            let existing = try await writer.events(in: window)
            try await writer.apply(CalendarEventPlanner.changes(drafts: drafts, existing: existing))
            return true
        } catch {
            // The vault is locked or the calendar refused the write: nothing is half-applied (one commit), and the
            // next change in her calendar tries again.
            return false
        }
    }
}
