//
//  VisitsToCloseViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The one action "Visits to close" takes itself: marking a past visit completed through `AppointmentService` (which
/// applies `AppointmentTransitions` and tells the server about a link visit). No-show and Cancel open their own sheets,
/// because they ask a question first (forgive, who cancelled). The list itself comes from the digest, which the vault
/// updates, so a closed visit leaves on its own.
@MainActor
@Observable
final class VisitsToCloseViewModel {
    /// The visits being marked now, so a second tap does nothing.
    private(set) var closingIDs: Set<UUID> = []
    private(set) var errorMessage: String?

    private let appointments: AppointmentService
    private let toasts: ToastService
    private let now: @Sendable () -> Date

    init(
        appointments: AppointmentService, toasts: ToastService = ToastService(),
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.appointments = appointments
        self.toasts = toasts
        self.now = now
    }

    // MARK: - Actions

    /// Fire-and-forget entry point for the button.
    func complete(_ id: UUID) {
        Task { await completeAsync(id) }
    }

    func completeAsync(_ id: UUID) async {
        guard !closingIDs.contains(id) else { return }
        closingIDs.insert(id)
        defer { closingIDs.remove(id) }
        do {
            try await appointments.complete(id: id, now: now())
            errorMessage = nil
            // The card leaves on its own (the digest updates), so the pill says it, with Undo (W33).
            CompletionUndo(toasts: toasts, appointments: appointments, now: now).offer(for: id)
        } catch {
            errorMessage = String(interface: LocalizedStringResource("appointment.error.action"))
        }
    }

    func dismissError() {
        errorMessage = nil
    }
}
