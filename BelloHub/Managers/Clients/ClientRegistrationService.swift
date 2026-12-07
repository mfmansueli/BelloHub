//
//  ClientRegistrationService.swift
//  BelloHub
//

import Foundation
import Observation
import os

/// The registration gate (D42, D59): the only way a client is created in the app. The free allowance is counted on
/// this iPhone, with no server call: the count is the larger of the vault ledger (every client id ever registered,
/// deleted ones included, in her iCloud) and the count kept in this iPhone's Keychain (`RegistrationAllowanceStoring`),
/// which survives deleting the app. A new, distinct client raises it by one; an edit or a duplicate (same id, or the
/// same phone as an existing client) does not; deleting a client never lowers it. Up to 10 are free; with a plan
/// (`SubscriptionStatusProviding`, proven on this iPhone) registrations are unlimited.
///
/// The first read after this version installs also raises the Keychain count to the ledger's, so accounts that already
/// registered clients keep their count (the migration of D59).
///
/// It also keeps the booking server in step (D61): whenever the count is read, it tells `newClientHold` whether new
/// clients who book online must wait for her (free registrations used and no plan).
///
/// It also keeps when she put Home's free-registration card away (FT-12, `RegistrationNudge`), in the session's
/// defaults, so every Home built in the session reads the same dismissals.
///
/// Created once at the root and read with `@Environment(ClientRegistrationService.self)`.
@MainActor
@Observable
final class ClientRegistrationService: ClientRegistering {
    private(set) var usage = RegistrationUsage.unknown
    /// When she put Home's registration card away, per count left.
    private(set) var nudgeDismissals: [RegistrationNudge.Dismissal]

    @ObservationIgnored private let vault: VaultService
    @ObservationIgnored private let subscription: any SubscriptionStatusProviding
    @ObservationIgnored private let allowance: any RegistrationAllowanceStoring
    @ObservationIgnored private let nudges: any RegistrationNudgeStoring
    @ObservationIgnored private let logger = Logger(subsystem: "app.bellohub", category: "registration")
    /// Where her "Stop online booking" switch goes when a save changes it (`BookingSyncService`, wired by
    /// `AppDependencies`); nil without a booking server.
    @ObservationIgnored weak var onlineBooking: (any OnlineBookingSwitching)?
    /// Where "hold new online clients" goes (D61: `BookingSyncService`, wired by `AppDependencies`); nil without a
    /// booking server.
    @ObservationIgnored weak var newClientHold: (any NewClientHoldSending)?

    /// The app passes `KeychainRegistrationAllowanceStore`; UI-test launches, previews and tests keep the count in
    /// memory. `nudges`: the app and UI-test launches pass `DefaultsRegistrationNudgeStore` with the session's
    /// defaults; previews and tests keep the dismissals in memory.
    init(
        vault: VaultService, subscription: any SubscriptionStatusProviding = UnsubscribedStatus(),
        allowance: any RegistrationAllowanceStoring = InMemoryRegistrationAllowanceStore(),
        nudges: any RegistrationNudgeStoring = InMemoryRegistrationNudgeStore()
    ) {
        self.vault = vault
        self.subscription = subscription
        self.allowance = allowance
        self.nudges = nudges
        nudgeDismissals = nudges.load()
    }

    // MARK: - Counter

    /// Reads the count again and sends the server's hold flag with it. `RootView` calls it when the session starts and
    /// whenever the plan changes; the booking sync calls it when clients arrived from the booking page.
    func refreshUsage() async {
        // Read again with the count: a deleted account clears the defaults while this service lives on.
        nudgeDismissals = nudges.load()
        guard let repository = vault.repository, let ledger = try? await repository.registrationLedger() else { return }
        publish(quota(ledgerCount: ledger.count))
    }

    /// D61: would one more new client need the plan now? Read fresh (the ledger and the plan as they are), for the
    /// approval of an online request. While the plan is not known yet (the first instant of a launch) the answer is
    /// no: a paying professional is never sent to the paywall by mistake.
    func needsPlanForNewClient() async -> Bool {
        guard subscription.knowsPlan, let repository = vault.repository,
              let ledger = try? await repository.registrationLedger() else { return false }
        let current = quota(ledgerCount: ledger.count)
        publish(current)
        return current.holdsNewClients
    }

    // MARK: - Home's card

    /// "Not now" on Home's registration card: away until fewer are left (or, once all are used, for a while).
    func dismissNudge(_ card: RegistrationNudge.Card, now: Date) {
        nudgeDismissals = RegistrationNudge.dismissing(card, in: nudgeDismissals, now: now)
        nudges.save(nudgeDismissals)
    }

    // MARK: - One client

    func register(_ client: Client) async throws -> RegistrationOutcome {
        let repository = try openRepository()
        let existing = try await repository.allClients()
        let previous = existing.first { $0.id == client.id }
        if let match = ClientDuplicateRules.existing(matching: client, in: existing) {
            // The same id is an edit; the same phone under another id is a duplicate and saves nothing.
            guard match.id == client.id else { return .duplicate(existingID: match.id) }
            try await repository.save(client)
            sendOnlineBooking(from: previous, to: client)
            return .updated
        }
        let ledger = try await repository.registrationLedger()
        let current = quota(ledgerCount: ledger.count)
        guard current.decision(forNewClients: 1) == .allowed else {
            publish(current)
            return .needsSubscription
        }
        try await repository.save(client)
        sendOnlineBooking(from: previous, to: client)
        // An id the ledger already holds (a deleted client's, coming back) was counted the first time.
        count(newClients: ledger.contains { $0.clientID == client.id } ? 0 : 1, before: current.used)
        await refreshUsage()
        return .registered
    }

    // MARK: - Many clients

    func knownClients() async throws -> [Client] {
        try await openRepository().allClients()
    }

    func importClients(_ clients: [Client]) async throws -> ClientImportResult {
        do {
            return try await registerBatch(clients)
        } catch {
            // The kind of failure only (never a client): the import screen's message is chosen from the same error.
            let kind = String(reflecting: type(of: error))
            let code = (error as NSError).code
            logger.error("import failed: \(kind, privacy: .public) \(code, privacy: .public)")
            throw error
        }
    }

    private func registerBatch(_ clients: [Client]) async throws -> ClientImportResult {
        let repository = try openRepository()
        let (fresh, duplicates) = ClientDuplicateRules.partition(clients, existing: try await repository.allClients())
        var result = ClientImportResult(duplicates: duplicates.count)
        let ledger = try await repository.registrationLedger()
        let counted = Set(ledger.map(\.clientID))
        let current = quota(ledgerCount: ledger.count)
        let allowed: Int
        switch current.decision(forNewClients: fresh.count) {
        case .allowed: allowed = fresh.count
        case .allowedPartially(let count): allowed = count
        case .needsSubscription: allowed = 0
        }
        var newlyCounted = 0
        for client in fresh.prefix(allowed) {
            try await repository.save(client)
            result.registered += 1
            if !counted.contains(client.id) { newlyCounted += 1 }
        }
        count(newClients: newlyCounted, before: current.used)
        result.blocked = fresh.count - result.registered
        await refreshUsage()
        return result
    }

    // MARK: - Test builds

    #if DEBUG
    /// Test builds only, never in Release: puts the free registrations back to 0 of 10 on this iPhone, so the owner
    /// can try the limit again with the account she already has (2026-11-29). Reinstalling cannot do it, since the
    /// count lives on this iPhone (D59), so both halves are cleared: the vault ledger and the Keychain count. Her
    /// clients stay.
    func resetFreeRegistrationsForTesting() async throws {
        try await openRepository().clearRegistrationLedger()
        // The one place the count goes down: `quota` and `count(newClients:before:)` only ever raise it.
        allowance.save(0)
        await refreshUsage()
    }
    #endif

    // MARK: - Private

    /// The counter the screens show, and the server's hold flag with it (only once the plan is known: an unknown plan
    /// reads as "no plan" and would hold a paying professional's new clients for a moment).
    private func publish(_ quota: RegistrationQuota) {
        usage = RegistrationUsage(quota: quota)
        guard subscription.knowsPlan else { return }
        newClientHold?.sendNewClientHold(quota.holdsNewClients)
    }

    /// The count as this iPhone knows it: the Keychain is raised to the ledger whenever the ledger is ahead (the first
    /// read after the update, or clients that arrived from the booking page), and never lowered.
    private func quota(ledgerCount: Int) -> RegistrationQuota {
        let stored = allowance.load() ?? 0
        if ledgerCount > stored { allowance.save(ledgerCount) }
        return RegistrationQuota(
            ledgerCount: ledgerCount, allowanceCount: stored, hasActivePlan: subscription.hasActivePlan
        )
    }

    /// `newClients` were just saved: the Keychain count goes up by that many from what was counted before.
    private func count(newClients: Int, before used: Int) {
        guard newClients > 0 else { return }
        allowance.save(max(allowance.load() ?? 0, used + newClients))
    }

    /// The server knows clients by phone: a save that changes her switch (or the phone of a stopped client) sends it.
    private func sendOnlineBooking(from previous: Client?, to client: Client) {
        for change in OnlineBookingSwitch.changes(from: previous, to: client) {
            onlineBooking?.setOnlineBookingStopped(phone: change.phone, stopped: change.stopped)
        }
    }

    private func openRepository() throws -> any ClientRecordRepository {
        guard let repository = vault.repository else { throw VaultRepositoryError.unavailable }
        return repository
    }
}
