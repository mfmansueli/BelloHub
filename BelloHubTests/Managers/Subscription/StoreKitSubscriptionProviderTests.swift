//
//  StoreKitSubscriptionProviderTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import StoreKit
import StoreKitTest
import Testing

/// The real StoreKit 2 provider against Xcode's local store (`SKTestSession` over a byte-for-byte copy of
/// `Config/BelloHub.storekit`, kept by `scripts/sync-server-contract.sh`): the store events the scripted fake cannot
/// prove, read through `SubscriptionService` and the on-device verifier the app uses (D59). Ask to Buy approved and
/// declined, a refund while the paywall is open, and a failed renewal with and without Billing Grace Period.
///
/// Completed purchases are made with the session's own `buyProduct` (no system sheet): `Product.purchase()` called
/// from a hosted unit test did not return on the iOS 26 simulator, even with `disableDialogs`. `buyProduct` skips Ask
/// to Buy, so those two tests buy through the service and wait for the store to record the request.
/// The local store signs real dates, so the service reads the real clock here, not `TestClock`. One session is the
/// whole simulator's store, so the suite runs one test at a time and each test starts from an empty store; a test that
/// waits on the store gives up after a minute instead of holding the run.
@MainActor
@Suite("StoreKitSubscriptionProvider", .serialized, .timeLimit(.minutes(1)))
struct StoreKitSubscriptionProviderTests {
    private final class BundleToken {}

    private let products = PlanProducts.current

    // MARK: - Products and entitlements

    @Test("The two products come from the store with their prices, monthly first")
    func offersListBothPeriods() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }

        let offers = try await StoreKitSubscriptionProvider(products: products).offers()

        // The amounts follow the simulator's storefront (a run in another region rounds them), so only their shape is
        // checked: both priced, the year cheaper than twelve months.
        #expect(offers.map(\.period) == [.monthly, .yearly])
        #expect(offers.allSatisfy { $0.price > 0 && !$0.displayPrice.isEmpty })
        #expect(offers.count == 2 && offers[1].price < offers[0].price * 12)
    }

    @Test("A completed purchase reads as an active plan that renews, through the store's updates")
    func purchaseProvesAPlan() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }
        let service = makeService()
        await service.start()
        defer { service.stop() }
        #expect(service.state == .none)

        try await buy(.monthly, in: session)

        #expect(await Wait.untilMain { service.hasActivePlan })
        guard case .active(.monthly, let expiresAt, true) = service.state else {
            Issue.record("expected an active monthly plan, got \(service.state)")
            return
        }
        #expect((expiresAt ?? .distantPast) > Date())
    }

    // MARK: - Ask to Buy

    @Test("Ask to Buy approved: no plan while it waits, then the plan arrives through the store's updates")
    func askToBuyApproved() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }
        session.askToBuyEnabled = true
        let service = makeService()
        await service.start()
        defer { service.stop() }

        let purchase = Task { try await service.purchase(.monthly) }
        defer { purchase.cancel() }
        let pending = try await pendingTransaction(in: session)
        await service.refreshState()
        #expect(!service.hasActivePlan)

        try session.approveAskToBuyTransaction(identifier: pending)

        #expect(await Wait.untilMain { service.hasActivePlan })
        #expect(service.state.period == .monthly)
        #expect(!service.isPurchasePending)
    }

    @Test("Ask to Buy declined: no plan, the gate stays closed and she can still subscribe")
    func askToBuyDeclined() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }
        session.askToBuyEnabled = true
        let service = makeService()
        await service.start()
        defer { service.stop() }

        let purchase = Task { try await service.purchase(.yearly) }
        defer { purchase.cancel() }
        try session.declineAskToBuyTransaction(identifier: try await pendingTransaction(in: session))

        // A decline sends the app nothing (StoreKit has no event for it), so the store is read again as the paywall
        // does when it reappears; the pending note runs out on its own (`PendingPurchase.lifetime`).
        await service.refreshState()
        #expect(service.state == .none)
        #expect(service.state.canSubscribe)
        let entitlements = try await StoreKitSubscriptionProvider(products: products).entitlements()
        #expect(!entitlements.contains { $0.productID == products.yearly && $0.renewal == .subscribed })
    }

    // MARK: - Refund

    @Test("A refund while the paywall is open takes the plan away through the store's updates")
    func refundWhilePaywallIsOpen() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }
        let service = makeService()
        await service.start()
        defer { service.stop() }
        let bought = try await buy(.monthly, in: session)
        #expect(await Wait.untilMain { service.hasActivePlan })

        try session.refundTransaction(identifier: bought)

        #expect(await Wait.untilMain { service.state == .revoked })
        #expect(!service.hasActivePlan)
        #expect(service.state.canSubscribe)
    }

    // MARK: - Billing retry

    @Test("A failed renewal without grace is a payment issue; once the card is fixed the plan comes back")
    func billingRetryWithoutGrace() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }
        session.shouldEnterBillingRetryOnRenewal = true
        session.billingGracePeriodIsEnabled = false
        let service = makeService()
        await service.start()
        defer { service.stop() }
        try await buy(.monthly, in: session)
        #expect(await Wait.untilMain { service.hasActivePlan })

        try session.forceRenewalOfSubscription(productIdentifier: products.monthly)

        #expect(await refreshed(service) { $0.state == .paymentIssue })
        #expect(!service.hasActivePlan)
        #expect(!service.state.canSubscribe)

        try session.resolveIssueForTransaction(identifier: try await transaction(for: .monthly, in: session))
        #expect(await refreshed(service) { $0.hasActivePlan })
    }

    @Test("A failed renewal with grace keeps the plan until the signed end of the grace period")
    func billingRetryWithGrace() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }
        session.shouldEnterBillingRetryOnRenewal = true
        session.billingGracePeriodIsEnabled = true
        let service = makeService()
        await service.start()
        defer { service.stop() }
        try await buy(.monthly, in: session)
        #expect(await Wait.untilMain { service.hasActivePlan })

        try session.forceRenewalOfSubscription(productIdentifier: products.monthly)

        #expect(await refreshed(service) {
            if case .inGracePeriod = $0.state { return true }
            return false
        })
        guard case .inGracePeriod(.monthly, let graceEnd) = service.state else {
            Issue.record("expected a monthly plan in grace, got \(service.state)")
            return
        }
        #expect((graceEnd ?? .distantPast) > Date())
        #expect(service.hasActivePlan)
    }

    // MARK: - Helpers

    /// A local store over the test bundle's copy of the app's configuration, emptied, with no system sheet.
    private func makeSession() throws -> SKTestSession {
        let url = try #require(Bundle(for: BundleToken.self).url(forResource: "BelloHub", withExtension: "storekit"))
        let session = try SKTestSession(contentsOf: url)
        session.resetToDefaultState()
        session.clearTransactions()
        session.disableDialogs = true
        return session
    }

    /// The service the app builds (`AppDependencies.makeLiveSubscription`), with the snapshot kept in memory.
    private func makeService() -> SubscriptionService {
        SubscriptionService(
            provider: StoreKitSubscriptionProvider(products: products),
            verifier: DeviceSubscriptionVerifier(products: products, store: FakeSubscriptionSnapshotStore())
        )
    }

    /// A purchase the local store completes at once, as if she had confirmed the sheet. Returns the store's id of
    /// the transaction it made, the one a refund names: `allTransactions()` did not list it yet now and then in a
    /// busy run (the ship run of 2026-12-07), although the store had sent it to the app.
    @discardableResult
    private func buy(_ period: PlanPeriod, in session: SKTestSession) async throws -> UInt {
        UInt(try await session.buyProduct(identifier: products.productID(for: period)).id)
    }

    /// Reads the store again until `condition` holds. A renewal that fails into billing retry or grace, and a fixed
    /// billing issue, change the subscription's status without a new transaction, so `Transaction.updates` does not
    /// always say so (QA-04a: waiting on the updates alone timed out now and then); the app reads the store again when
    /// it returns to the foreground, which is what this does.
    private func refreshed(
        _ service: SubscriptionService, _ condition: @escaping @MainActor @Sendable (SubscriptionService) -> Bool
    ) async -> Bool {
        await Wait.until(timeout: .seconds(30)) {
            await service.refreshState()
            return await condition(service)
        }
    }

    /// The purchase waiting for a parent's answer, once the store has recorded it (`buyProduct` skips Ask to Buy, so
    /// these purchases go through the provider).
    private func pendingTransaction(in session: SKTestSession) async throws -> UInt {
        await Wait.until(timeout: .seconds(20)) {
            session.allTransactions().contains { $0.pendingAskToBuyConfirmation }
        }
        return try #require(session.allTransactions().last { $0.pendingAskToBuyConfirmation }).identifier
    }

    /// The latest transaction of `period` (a renewal's, after one), once the store lists it.
    private func transaction(for period: PlanPeriod, in session: SKTestSession) async throws -> UInt {
        let id = products.productID(for: period)
        await Wait.untilMain(timeout: .seconds(20)) {
            session.allTransactions().contains { $0.productIdentifier == id }
        }
        return try #require(session.allTransactions().last { $0.productIdentifier == id }).identifier
    }
}
