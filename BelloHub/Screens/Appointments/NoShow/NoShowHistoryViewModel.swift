//
//  NoShowHistoryViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of a client's no-show history (4.11): her count under the rule, the lines that make it up,
/// forgiving a miss (D13) and starting her count from zero, which also lets her book online again. History is never
/// deleted.
@MainActor
@Observable
final class NoShowHistoryViewModel {
    let clientID: UUID
    private(set) var client: Client?
    private(set) var status: NoShowStatus?
    private(set) var entries: [NoShowHistoryEntry] = []
    private(set) var policy: NoShowPolicy = .standard
    private(set) var business: AgendaBusinessContext
    private(set) var isLoading = true
    private(set) var isMissing = false
    private(set) var errorMessage: String?
    private(set) var actionErrorMessage: String?
    private(set) var isWorking = false
    /// Her count was just started from zero (the screen says so).
    private(set) var didReset = false

    private let vault: VaultService
    private let appointments: AppointmentService
    private let profile: ProfileService
    private let setup: BookingSetupService
    /// Where "Allow online booking again" goes on the server (`BookingSyncService`); nil without a booking server.
    private let onlineBooking: (any OnlineBookingSwitching)?
    private let toasts: ToastService
    private let now: @Sendable () -> Date

    init(
        clientID: UUID, vault: VaultService, appointments: AppointmentService, profile: ProfileService,
        setup: BookingSetupService, onlineBooking: (any OnlineBookingSwitching)? = nil,
        toasts: ToastService = ToastService(), now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.clientID = clientID
        self.onlineBooking = onlineBooking
        self.toasts = toasts
        self.vault = vault
        self.appointments = appointments
        self.profile = profile
        self.setup = setup
        self.now = now
        business = AgendaBusinessContext(profile: profile.profile)
    }

    // MARK: - Derived

    /// "Allow online booking again" is offered when the limit has been reached or booking is stopped for her.
    var offersReset: Bool {
        guard let client, let status else { return false }
        return status.limitReached || client.onlineBookingStopped
    }

    /// After "Allow online booking again": whether the booking page has it yet (waiting, failed, or no phone to send it
    /// by). Nil before she taps it, or without a booking server.
    var onlineBookingState: OnlineBookingSendState? {
        guard didReset, let onlineBooking else { return nil }
        return onlineBooking.onlineBookingState(phone: client?.phoneE164)
    }

    // MARK: - Actions

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        business = AgendaBusinessContext(profile: profile.profile)
        guard let repository = vault.repository else {
            isLoading = false
            errorMessage = String(interface: LocalizedStringResource("noShowHistory.error.load"))
            return
        }
        do {
            guard let loaded = try await repository.client(id: clientID) else {
                isMissing = true
                isLoading = false
                return
            }
            if !setup.hasLoaded { try? await setup.load(timeZoneID: business.timeZone.identifier) }
            let history = try await appointments.appointments(for: clientID)
            apply(client: loaded, history: history)
            errorMessage = nil
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = String(interface: LocalizedStringResource("noShowHistory.error.load"))
        }
    }

    /// Forgives one missed visit: it stays in the history and stops counting.
    func forgive(_ entry: NoShowHistoryEntry) {
        Task { await forgiveAsync(entry) }
    }

    func forgiveAsync(_ entry: NoShowHistoryEntry) async {
        guard !isWorking, entry.canForgive else { return }
        isWorking = true
        defer { isWorking = false }
        do {
            try await appointments.markNoShow(id: entry.id, forgive: true, now: now())
            didReset = false
            await loadAsync()
            actionErrorMessage = nil
            // W26: the chip changes in place; VoiceOver hears it.
            toasts.announce(AgendaToast.forgiven, haptic: true)
        } catch {
            actionErrorMessage = String(interface: LocalizedStringResource("noShowHistory.error.save"))
        }
    }

    /// Starts her count from zero and opens online booking for her again. The history stays.
    func resetCount() {
        Task { await resetCountAsync() }
    }

    func resetCountAsync() async {
        guard !isWorking, var updated = client else { return }
        guard let repository = vault.repository else {
            // W27: the vault is closed (locked, unavailable): it used to do nothing.
            toasts.show(AgendaToast.countResetFailed, kind: .problem)
            return
        }
        isWorking = true
        defer { isWorking = false }
        updated.noShowCountResetAt = now()
        updated.onlineBookingStopped = false
        updated.stopReason = nil
        do {
            try await repository.save(updated)
            sendAllowAgain(phone: updated.phoneE164)
            didReset = true
            await loadAsync()
            actionErrorMessage = nil
            // W27: the notice says it in place; VoiceOver hears it.
            toasts.announce(AgendaToast.countReset, haptic: true)
        } catch {
            actionErrorMessage = String(interface: LocalizedStringResource("noShowHistory.error.save"))
        }
    }

    /// Sends "Allow online booking again" once more after the booking page refused it.
    func retryOnlineBooking() {
        guard let phone = client?.phoneE164, !phone.isEmpty else {
            // W28: online booking goes by phone number; without one the retry used to do nothing.
            toasts.show(AgendaToast.needsPhone, kind: .problem)
            return
        }
        sendAllowAgain(phone: phone)
    }

    func dismissActionError() {
        actionErrorMessage = nil
    }

    // MARK: - Private

    private func sendAllowAgain(phone: String?) {
        guard let phone, !phone.isEmpty else { return }
        onlineBooking?.allowOnlineBookingAgain(phone: phone)
    }

    private func apply(client loaded: Client, history: [Appointment]) {
        client = loaded
        policy = setup.setup.noShow
        let current = now()
        let calendar = business.calendar
        status = NoShowEvaluator.status(
            policy: policy, client: loaded, appointments: history, now: current, calendar: calendar
        )
        entries = NoShowHistoryBuilder.entries(
            policy: policy, client: loaded, appointments: history, now: current, calendar: calendar
        )
    }
}
