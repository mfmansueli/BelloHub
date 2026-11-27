//
//  SubscriptionService.swift
//  BelloHub
//

import Foundation
import Observation

/// Her Bello Hub Pro plan (D33, D59): the one place the app reads the store. It answers the registration gate
/// (`SubscriptionStatusProviding`) and the Plan screen, listens for the store's updates for the whole session, and
/// believes only what the on-device verifier proves from Apple's signed data. At launch, and whenever the store cannot
/// be read, the last proven state stands (never past its signed end). Nothing about a purchase goes to our server.
/// Created once at the root and shared through the environment.
@MainActor
@Observable
final class SubscriptionService: SubscriptionStatusProviding {
    private(set) var state = SubscriptionState.unknown
    private(set) var offers: [PlanOffer] = []
    private(set) var isLoadingOffers = false
    /// The store could not list the products (no storefront, no network).
    private(set) var offersErrorMessage: String?
    /// When a purchase came back `.pending` (Ask to Buy, the bank's check), kept across launches when `defaults` is
    /// given; cleared once a plan is proven.
    private(set) var pendingSince: Date?

    private let provider: any SubscriptionProviding
    private let verifier: any SubscriptionVerifying
    private let now: @Sendable () -> Date
    private let defaults: UserDefaults?
    private var updates: Task<Void, Never>?

    /// The app passes `StoreKitSubscriptionProvider` and `DeviceSubscriptionVerifier`; DEBUG launches pass a scripted
    /// store (`preview`, UI tests).
    /// `defaults` keeps a pending purchase across launches (the app passes its suite; nil keeps it in memory).
    init(
        provider: any SubscriptionProviding, verifier: any SubscriptionVerifying,
        now: @escaping @Sendable () -> Date = { Date() }, defaults: UserDefaults? = nil
    ) {
        self.provider = provider
        self.verifier = verifier
        self.now = now
        self.defaults = defaults
        pendingSince = defaults?.object(forKey: DefaultsKey.planPendingPurchaseAt) as? Date
    }

    var hasActivePlan: Bool { state.hasActivePlan }
    /// A purchase is waiting for someone's approval (`PendingPurchase`).
    var isPurchasePending: Bool { PendingPurchase.isWaiting(since: pendingSince, now: now(), state: state) }
    var knowsPlan: Bool { state != .unknown }

    // MARK: - Lifecycle

    /// Shows the last proven state at once, reads the store, and starts following its updates for the session. Safe
    /// to call twice.
    func start() async {
        if state == .unknown, let cached = await verifier.cachedState(now: now()) { state = cached }
        await refreshState()
        guard updates == nil else { return }
        updates = Task { [weak self, provider] in
            for await _ in provider.updates() {
                guard let self else { return }
                await self.refreshState()
            }
        }
    }

    func stop() {
        updates?.cancel()
        updates = nil
    }

    /// The store's verified entitlements through the verifier; when the store cannot be read, the last proven state
    /// (or none).
    func refreshState() async {
        do {
            let entitlements = try await provider.entitlements()
            state = await verifier.verify(entitlements, now: now())
            if state.hasActivePlan { notePending(nil) }
        } catch {
            state = await verifier.cachedState(now: now()) ?? .none
        }
    }

    // MARK: - Offers

    /// Entry point for `.task`; a second call while one runs does nothing.
    func loadOffers() async {
        guard !isLoadingOffers else { return }
        isLoadingOffers = true
        offersErrorMessage = nil
        defer { isLoadingOffers = false }
        do {
            offers = try await provider.offers()
            if offers.isEmpty { offersErrorMessage = Self.unavailableMessage }
        } catch {
            offersErrorMessage = Self.unavailableMessage
        }
    }

    func offer(for period: PlanPeriod) -> PlanOffer? {
        offers.first { $0.period == period }
    }

    // MARK: - Buying

    func purchase(_ period: PlanPeriod) async throws -> PurchaseOutcome {
        let outcome = try await provider.purchase(period)
        if outcome == .purchased { await refreshState() }
        if outcome == .pending { notePending(now()) }
        return outcome
    }

    /// "Restore purchases": the App Store syncs her purchases, then the plan is read again. Whether a plan came back is
    /// what the verified entitlements say, not what the sync call returned.
    func restorePurchases() async throws -> PurchaseOutcome {
        try await provider.syncPurchases()
        await refreshState()
        return hasActivePlan ? .purchased : .nothingToRestore
    }

    /// Opens the system's "Manage subscription" sheet. Returns false when it could not be shown.
    @discardableResult
    func manageSubscription() async -> Bool {
        do {
            try await provider.showManageSubscriptions()
            return true
        } catch {
            return false
        }
    }

    // MARK: - Private

    private func notePending(_ date: Date?) {
        guard pendingSince != date else { return }
        pendingSince = date
        if let date {
            defaults?.set(date, forKey: DefaultsKey.planPendingPurchaseAt)
        } else {
            defaults?.removeObject(forKey: DefaultsKey.planPendingPurchaseAt)
        }
    }

    private static var unavailableMessage: String {
        String(interface: LocalizedStringResource(
            "plan.error.unavailable",
            defaultValue: "The App Store could not show the plans right now. Check your connection and try again."
        ))
    }
}
