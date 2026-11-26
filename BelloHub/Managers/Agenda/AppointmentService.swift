//
//  AppointmentService.swift
//  BelloHub
//

import Foundation
import Observation

/// The calendar's writes and reads, in one place: every screen that books, moves, cancels or closes a visit goes
/// through it, so the rules in `AppointmentTransitions` are applied once and a failed write never half-changes a visit.
/// It keeps no copy of the calendar: screens that show a range read `stream(in:)` (the vault pushes every change) or
/// `appointments(in:)`, so there is nothing to clear on lock or sign-out.
@MainActor
@Observable
final class AppointmentService {
    /// Looked up on each use, because the vault may be unavailable (nil) when the store could not be opened.
    private let source: @MainActor () -> (any AgendaRepository)?
    /// Hears every change she makes to a visit that came from her link, so the server booking follows
    /// (`BookingSyncService` sets itself here). Nil in previews and screens without a server.
    @ObservationIgnored weak var linkChanges: (any LinkVisitChangeReporting)?

    init(vault: VaultService) {
        source = { vault.repository }
    }

    init(repository: any AgendaRepository) {
        source = { repository }
    }

    // MARK: - Reading

    /// Appointments that overlap `range`, now and after every change; empty when the vault is unavailable.
    func stream(in range: DateInterval) -> AsyncStream<[Appointment]> {
        source()?.appointments(in: range) ?? AsyncStream { $0.finish() }
    }

    func appointments(in range: DateInterval) async throws -> [Appointment] {
        try await requireRepository().loadAppointments(in: range)
    }

    func appointments(for clientID: UUID) async throws -> [Appointment] {
        try await requireRepository().appointments(for: clientID)
    }

    func appointment(id: UUID) async throws -> Appointment? {
        try await requireRepository().appointment(id: id)
    }

    // MARK: - Writing

    /// Stores a new visit (the screens have already shown her any warnings; booking is her decision).
    func book(_ appointment: Appointment) async throws {
        try await requireRepository().save(appointment)
    }

    /// Associates a manual visit with its server booking after registration succeeds. Keep the original visit id,
    /// so a later inbox sync updates this visit rather than creating a second calendar entry.
    func linkManualBooking(id: UUID, bookingID: String) async throws {
        let repository = try requireRepository()
        guard var visit = try await repository.appointment(id: id), visit.origin == .manual else {
            throw VaultRepositoryError.notFound
        }
        guard visit.bookingID == nil || visit.bookingID == bookingID else { return }
        visit.bookingID = bookingID
        visit.manualBookingSyncIssue = nil
        try await repository.save(visit)
    }

    /// Keep a server refusal on the visit itself, so the warning survives relaunch and a queue entry can be dropped.
    func markManualBookingIssue(id: UUID, issue: ManualBookingSyncIssue) async throws {
        let repository = try requireRepository()
        guard var visit = try await repository.appointment(id: id), visit.origin == .manual,
              visit.bookingID == nil, visit.status.holdsTime else { return }
        visit.manualBookingSyncIssue = issue
        try await repository.save(visit)
    }

    /// Clears the booking-site warning from the manual visits in `range` that no longer go to the booking site
    /// (`registers` says false: her page is not online, or the client has no phone, D-E). Silent: no warning stays and
    /// nothing is retried. Returns how many visits it cleared.
    @discardableResult
    func clearManualBookingIssues(
        in range: DateInterval, unless registers: @MainActor (Appointment) async -> Bool
    ) async throws -> Int {
        let repository = try requireRepository()
        var cleared = 0
        for visit in try await repository.loadAppointments(in: range)
        where visit.manualBookingSyncIssue != nil && visit.bookingID == nil {
            guard await !registers(visit) else { continue }
            var quiet = visit
            quiet.manualBookingSyncIssue = nil
            try await repository.save(quiet)
            cleared += 1
        }
        return cleared
    }

    /// Clears the booking-site warning of one manual visit that does not go to the booking site (D-E).
    func clearManualBookingIssue(id: UUID) async throws {
        let repository = try requireRepository()
        guard var visit = try await repository.appointment(id: id), visit.manualBookingSyncIssue != nil else { return }
        visit.manualBookingSyncIssue = nil
        try await repository.save(visit)
    }

    /// Keeps on the link visit of `bookingID` that the booking site refused her move (CALENDAR-APPOINTMENTS-07).
    func markMoveRefused(bookingID: String, refusal: LinkMoveRefusal) async throws {
        let repository = try requireRepository()
        guard var visit = try await repository.linkedAppointments().first(where: { $0.bookingID == bookingID }) else {
            return
        }
        visit.moveRefusal = refusal
        try await repository.save(visit)
    }

    /// She keeps the visit at the time the booking site holds: the refused move is forgotten.
    func dismissMoveRefusal(id: UUID) async throws {
        let repository = try requireRepository()
        guard var visit = try await repository.appointment(id: id), visit.moveRefusal != nil else { return }
        visit.moveRefusal = nil
        try await repository.save(visit)
    }

    /// Link visits that still hold time and whose last move the booking site refused, soonest first.
    func refusedMoves() async throws -> [Appointment] {
        try await requireRepository().linkedAppointments()
            .filter { $0.moveRefusal != nil && $0.status.holdsTime }
            .sorted { $0.startsAt < $1.startsAt }
    }

    /// Remove only the unlinked manual visit just created when the server definitively rejects its time.
    func discardUnlinkedManualBooking(id: UUID) async throws {
        let repository = try requireRepository()
        guard let visit = try await repository.appointment(id: id), visit.origin == .manual,
              visit.bookingID == nil else { return }
        try await repository.deleteAppointment(id: id)
    }

    /// Throws `AppointmentTransitions.Refusal.closed` when the visit no longer holds its time.
    @discardableResult
    func reschedule(id: UUID, to start: Date, now: Date = Date()) async throws -> Appointment {
        try await change(id, onlyWhileOpen: true) { AppointmentTransitions.rescheduled($0, to: start, now: now) }
    }

    /// Her edit of a visit that still holds its time (D62-7): `edit` returns the visit to store
    /// (`AppointmentEditRules.edited`). Throws `AppointmentTransitions.Refusal.closed` once it no longer holds its
    /// time.
    @discardableResult
    func edit(
        id: UUID, now: Date = Date(), _ edit: (Appointment) -> Appointment
    ) async throws -> Appointment {
        try await change(id, onlyWhileOpen: true) { current in
            var edited = edit(current)
            if edited != current { edited.updatedAt = now }
            return edited
        }
    }

    /// `policy` is the one that applied when the visit was booked (a snapshot), never today's policy (D47). Throws
    /// `AppointmentTransitions.Refusal.closed` when the visit no longer holds its time.
    @discardableResult
    func cancel(
        id: UUID, by who: CancelledBy, policy: CancellationPolicy, reason: String? = nil, now: Date = Date()
    ) async throws -> Appointment {
        try await change(id, onlyWhileOpen: true) {
            var cancelled = AppointmentTransitions.cancelled($0, by: who, policy: policy, now: now)
            // Her private reason (WORK-09): kept on the visit, never part of what reaches the booking page.
            cancelled.cancellationReason = reason.flatMap { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .flatMap { $0.isEmpty ? nil : $0 }
            return cancelled
        }
    }

    @discardableResult
    func markNoShow(id: UUID, forgive: Bool, now: Date = Date()) async throws -> Appointment {
        try await change(id) { AppointmentTransitions.noShow($0, forgive: forgive, now: now) }
    }

    @discardableResult
    func complete(id: UUID, now: Date = Date()) async throws -> Appointment {
        try await change(id) { AppointmentTransitions.completed($0, now: now) }
    }

    /// Undoes a close she just made (`AppointmentTransitions.canReopen`). Throws `Refusal.closed` once the undo time
    /// has passed. For a no-show from her link the server forgets the mark (`LinkVisitChange.noShowForgiven`).
    @discardableResult
    func reopen(id: UUID, now: Date = Date()) async throws -> Appointment {
        let repository = try requireRepository()
        guard let current = try await repository.appointment(id: id) else { throw VaultRepositoryError.notFound }
        guard AppointmentTransitions.canReopen(current, now: now) else { throw AppointmentTransitions.Refusal.closed }
        return try await change(id) { AppointmentTransitions.reopened($0, now: now) }
    }

    @discardableResult
    func reportLate(id: UUID, byMinutes minutes: Int, now: Date = Date()) async throws -> Appointment {
        try await change(id) { AppointmentTransitions.late($0, byMinutes: minutes, now: now) }
    }

    /// Remembers that she opened a reminder chat for the visit (D31: "Reminders ready" then shows it as opened). The
    /// app never sends by itself, so this means "she was about to send".
    @discardableResult
    func markReminderSent(id: UUID, now: Date = Date()) async throws -> Appointment {
        try await change(id) {
            var visit = $0
            visit.reminderSentAt = now
            visit.updatedAt = now
            return visit
        }
    }

    /// Puts a visit in one of the client's treatment plans, or takes it out (D62-9). Kept on the iPhone: the booking
    /// page never hears of plans, so a link visit's booking is not touched.
    @discardableResult
    func setSessionPlan(id: UUID, planID: UUID?) async throws -> Appointment {
        try await change(id) {
            var visit = $0
            visit.sessionPlanID = planID
            return visit
        }
    }

    /// Records that she says she sent the reminder herself (routine-a item 6). The app never sees WhatsApp, so this is
    /// her statement, kept apart from `reminderSentAt` (the chat was opened) and shown as "marked as sent by you".
    /// D62-8 "She confirmed": the client said yes to her (on WhatsApp, in person). A visit from her link tells the
    /// server too, so the client's page shows it confirmed. A visit already confirmed keeps its first instant.
    @discardableResult
    func markClientConfirmed(id: UUID, now: Date = Date()) async throws -> Appointment {
        try await change(id) {
            guard $0.clientConfirmedAt == nil else { return $0 }
            var visit = $0
            visit.clientConfirmedAt = now
            visit.updatedAt = now
            return visit
        }
    }

    @discardableResult
    func markReminderSentByHer(id: UUID, now: Date = Date()) async throws -> Appointment {
        try await change(id) {
            var visit = $0
            visit.reminderMarkedSentAt = now
            visit.updatedAt = now
            return visit
        }
    }

    // MARK: - Private

    private func change(
        _ id: UUID, onlyWhileOpen: Bool = false, _ transition: (Appointment) -> Appointment
    ) async throws -> Appointment {
        let repository = try requireRepository()
        guard let current = try await repository.appointment(id: id) else { throw VaultRepositoryError.notFound }
        if onlyWhileOpen, !AppointmentTransitions.canMoveOrCancel(current) {
            throw AppointmentTransitions.Refusal.closed
        }
        let changed = transition(current)
        try await repository.save(changed)
        // Only after the vault took it: a failed save changes nothing anywhere.
        if let change = LinkVisitChange.change(from: current, to: changed) { linkChanges?.linkVisitChanged(change) }
        return changed
    }

    private func requireRepository() throws -> any AgendaRepository {
        guard let repository = source() else { throw VaultRepositoryError.unavailable }
        return repository
    }
}
