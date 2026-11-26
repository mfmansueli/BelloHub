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
/// The local store signs real dates, so the service reads the real clock here, not `TestClock`. One session is the
/// whole simulator's store, so the suite runs one test at a time and each test starts from an empty store.
@MainActor
@Suite("StoreKitSubscriptionProvider", .serialized)
struct StoreKitSubscriptionProviderTests {
    private final class BundleToken {}

    private let products = PlanProducts.current

    // MARK: - Products and purchase

    @Test("The two products come from the store with their prices, monthly first")
    func offersListBothPeriods() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }

        let offers = try await StoreKitSubscriptionProvider(products: products).offers()

        #expect(offers.map(\.period) == [.monthly, .yearly])
        #expect(offers.map(\.price) == [Decimal(string: "14.99"), Decimal(string: "149.99")])
    }

    @Test("A purchase the store completes proves an active plan that renews")
    func purchaseProvesAPlan() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }
        let service = makeService()

        let outcome = try await service.purchase(.monthly)

        #expect(outcome == .purchased)
        guard case .active(.monthly, let expiresAt, true) = service.state else {
            Issue.record("expected an active monthly plan, got \(service.state)")
            return
        }
        #expect((expiresAt ?? .distantPast) > Date())
    }

    @Test("A transaction whose signature fails never becomes a plan")
    func unverifiedPurchaseIsRefused() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }
        try await session.setSimulatedError(.verification(.invalidSignature), forAPI: .verification)
        let service = makeService()

        await #expect(throws: SubscriptionError.unverified) { try await service.purchase(.monthly) }
        #expect(!service.hasActivePlan)
        try await session.setSimulatedError(nil, forAPI: .verification)
    }

    // MARK: - Ask to Buy

    @Test("Ask to Buy approved: pending first, then the plan arrives through the store's updates")
    func askToBuyApproved() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }
        session.askToBuyEnabled = true
        let service = makeService()
        await service.start()
        defer { service.stop() }

        #expect(try await service.purchase(.monthly) == .pending)
        #expect(service.isPurchasePending)
        #expect(!service.hasActivePlan)

        try session.approveAskToBuyTransaction(identifier: try pendingTransaction(in: session))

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

        #expect(try await service.purchase(.yearly) == .pending)
        try session.declineAskToBuyTransaction(identifier: try pendingTransaction(in: session))

        // A decline sends the app nothing (StoreKit has no event for it), so the store is read again as the paywall
        // does when it reappears; the pending note runs out on its own (`PendingPurchase.lifetime`).
        await service.refreshState()
        #expect(service.state == .none)
        #expect(service.state.canSubscribe)
        #expect(try await StoreKitSubscriptionProvider(products: products).entitlements().isEmpty)

        session.askToBuyEnabled = false
        #expect(try await service.purchase(.yearly) == .purchased)
        #expect(service.state.period == .yearly)
        #expect(!service.isPurchasePending)
    }

    // MARK: - Refund

    @Test("A refund while the paywall is open takes the plan away through the store's updates")
    func refundWhilePaywallIsOpen() async throws {
        let session = try makeSession()
        defer { session.clearTransactions() }
        let service = makeService()
        await service.start()
        defer { service.stop() }
        #expect(try await service.purchase(.monthly) == .purchased)
        #expect(service.hasActivePlan)

        try session.refundTransaction(identifier: try transaction(for: .monthly, in: session))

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
        #expect(try await service.purchase(.monthly) == .purchased)

        try session.forceRenewalOfSubscription(productIdentifier: products.monthly)

        #expect(await Wait.untilMain { service.state == .paymentIssue })
        #expect(!service.hasActivePlan)
        #expect(!service.state.canSubscribe)

        try session.resolveIssueForTransaction(identifier: try transaction(for: .monthly, in: session))
        let back = await Wait.until(timeout: .seconds(15)) { @MainActor in
            await service.refreshState()
            return service.hasActivePlan
        }
        #expect(back)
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
        #expect(try await service.purchase(.monthly) == .purchased)

        try session.forceRenewalOfSubscription(productIdentifier: products.monthly)

        #expect(await Wait.untilMain {
            if case .inGracePeriod = service.state { return true }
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

    private func pendingTransaction(in session: SKTestSession) throws -> UInt {
        try #require(session.allTransactions().last { $0.pendingAskToBuyConfirmation }).identifier
    }

    private func transaction(for period: PlanPeriod, in session: SKTestSession) throws -> UInt {
        let id = products.productID(for: period)
        return try #require(session.allTransactions().last { $0.productIdentifier == id }).identifier
    }
}
