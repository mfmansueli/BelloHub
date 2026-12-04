//
//  UITestSubscriptionProvider.swift
//  BelloHub
//

#if DEBUG
import Foundation
import os

/// A store that answers the way a UI test tells it to (`-uiPlan none|active|pending|grace|paymentIssue|revoked`),
/// with prices written for the launch locale, because a UI test cannot drive the App Store sheet. It reports its plan
/// as a verified entitlement, so the on-device verifier decides as it does in the app. `pending` answers a purchase
/// the way Ask to Buy does. DEBUG only: a Release build only talks to StoreKit.
final class UITestSubscriptionProvider: SubscriptionProviding, Sendable {
    enum Scenario: String, Sendable {
        /// `none`: no plan (not `.none`, which reads as an empty optional).
        case noPlan = "none"
        case active
        /// A purchase waits for someone's approval (Ask to Buy).
        case pending
        /// The payment failed and Apple keeps access open (Billing Grace Period).
        case grace
        /// The payment failed and Apple retries with no grace (billing retry).
        case paymentIssue
        /// Apple refunded the plan.
        case revoked
    }

    private let entitlementsNow: OSAllocatedUnfairLock<[StoreEntitlement]>
    private let scenario: Scenario
    private let products: PlanProducts
    private let locale: Locale

    convenience init(hasPlan: Bool, products: PlanProducts = .current, locale: Locale = .current) {
        self.init(scenario: hasPlan ? .active : .noPlan, products: products, locale: locale)
    }

    init(scenario: Scenario, products: PlanProducts = .current, locale: Locale = .current) {
        self.scenario = scenario
        self.products = products
        self.locale = locale
        entitlementsNow = OSAllocatedUnfairLock(initialState: Self.entitlements(scenario, products: products))
    }

    func offers() async throws -> [PlanOffer] {
        let style = Decimal.FormatStyle.Currency(code: "EUR").locale(locale)
        let monthly = Decimal(string: "14.99") ?? 0
        let yearly = Decimal(string: "149.99") ?? 0
        return [
            PlanOffer(period: .monthly, displayPrice: monthly.formatted(style), price: monthly, priceFormat: style),
            PlanOffer(period: .yearly, displayPrice: yearly.formatted(style), price: yearly, priceFormat: style)
        ]
    }

    func purchase(_ period: PlanPeriod) async throws -> PurchaseOutcome {
        if scenario == .pending { return .pending }
        let bought = StoreEntitlement(
            productID: products.productID(for: period), renewal: .subscribed,
            expiresAt: Date().addingTimeInterval(365 * 86_400), startedAt: Date()
        )
        entitlementsNow.withLock { $0 = [bought] }
        return .purchased
    }

    func syncPurchases() async throws {}

    func entitlements() async throws -> [StoreEntitlement] {
        entitlementsNow.withLock { $0 }
    }

    func updates() -> AsyncStream<Void> {
        AsyncStream { $0.finish() }
    }

    func showManageSubscriptions() async {}

    private static func entitlements(_ scenario: Scenario, products: PlanProducts) -> [StoreEntitlement] {
        let yearly = products.productID(for: .yearly)
        let now = Date()
        switch scenario {
        case .noPlan, .pending:
            return []
        case .active:
            return [StoreEntitlement(
                productID: yearly, renewal: .subscribed, expiresAt: now.addingTimeInterval(365 * 86_400),
                startedAt: now.addingTimeInterval(-30 * 86_400)
            )]
        case .grace:
            return [StoreEntitlement(
                productID: yearly, renewal: .gracePeriod, expiresAt: now.addingTimeInterval(-86_400),
                graceExpiresAt: now.addingTimeInterval(6 * 86_400)
            )]
        case .paymentIssue:
            return [StoreEntitlement(
                productID: yearly, renewal: .billingRetry, expiresAt: now.addingTimeInterval(-86_400)
            )]
        case .revoked:
            return [StoreEntitlement(
                productID: yearly, renewal: .revoked, expiresAt: now.addingTimeInterval(200 * 86_400),
                revokedAt: now.addingTimeInterval(-3600)
            )]
        }
    }
}
#endif
