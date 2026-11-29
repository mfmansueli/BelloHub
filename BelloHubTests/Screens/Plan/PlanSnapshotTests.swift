//
//  PlanSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Plan's hero (`PlanHero` on `HeroCard`, with the `CountRing`) and its period tiles (`PlanPeriodChoice`,
/// `PlanPeriodTile`) in every snapshot cell (`ComponentSnapshot`), at the page's regular and tight densities, with
/// each market's storefront price as the App Store writes it (rupiah, lira and rupees are the longest).
@MainActor
@Suite("Plan snapshots")
struct PlanSnapshotTests {
    /// Defects in Plan's own files, reported to their owner and kept visible until fixed (SNAP-1).
    private static let hero = "Plan hero: the ring narrows the title at AX sizes (reported, SNAP-1)"
    private static let tiles = "Plan tiles: prices break inside the number, the saving badge is cut (reported, SNAP-1)"

    @Test("The hero fits in every language, theme, text size and width")
    func hero() async {
        await ComponentSnapshot("PlanHero")
            .state("no plan, 6 left") { _ in
                PlanHero(state: .none, allowance: Self.allowance(used: 4), density: .regular)
            }
            .state("no plan, none left, tight") { _ in
                PlanHero(state: .none, allowance: Self.allowance(used: 10), density: .tight)
            }
            .state("active, renews") { _ in
                PlanHero(
                    state: .active(period: .yearly, expiresAt: Self.renewal, willRenew: true), allowance: nil,
                    density: .regular
                )
            }
            .knownIssue("abonnement", because: Self.hero)
            .sweep()
    }

    @Test("The period tiles fit in every language, theme, text size and width")
    func periods() async {
        await ComponentSnapshot("PlanPeriodChoice")
            .state("yearly chosen, regular") { context in
                PlanPeriodChoice(
                    offers: Self.offers(context), isLoading: false, choice: .yearly, savingsPercent: 17,
                    onChoose: { _ in }
                )
            }
            .state("monthly chosen, tight") { context in
                PlanPeriodChoice(
                    offers: Self.offers(context), isLoading: false, choice: .monthly, savingsPercent: 17,
                    density: .tight, onChoose: { _ in }
                )
            }
            .knownIssue("PlanPeriodChoice ·", because: Self.tiles)
            .sweep()
    }

    // MARK: - Helpers

    private static let renewal = Date(timeIntervalSince1970: 1_798_675_200)

    private static func allowance(used: Int) -> PlanAllowance? {
        PlanAllowance(
            usage: RegistrationUsage(quota: RegistrationQuota(ledgerCount: used, hasActivePlan: false)),
            state: .none, mode: .plan
        )
    }

    /// The storefront writes the prices in its currency and the device's format; a plausible plan price per market.
    private static func offers(_ context: SnapshotContext) -> [PlanOffer] {
        let store = Storefront(context.localization)
        let format = Decimal.FormatStyle.Currency(code: store.code).locale(context.locale)
        return [
            PlanOffer(period: .monthly, displayPrice: store.monthly.formatted(format), price: store.monthly),
            PlanOffer(period: .yearly, displayPrice: store.yearly.formatted(format), price: store.yearly)
        ]
    }

    /// A market's currency and plausible plan prices.
    private struct Storefront {
        let code: String
        let monthly: Decimal
        let yearly: Decimal

        init(_ localization: AppLocalization) {
            switch localization {
            case .ptBR: (code, monthly, yearly) = ("BRL", 39.90, 399.90)
            case .esMX: (code, monthly, yearly) = ("MXN", 199, 1_999)
            case .en, .es419: (code, monthly, yearly) = ("USD", 9.99, 99.99)
            case .enGB: (code, monthly, yearly) = ("GBP", 8.99, 89.99)
            case .tr: (code, monthly, yearly) = ("TRY", 349.99, 3_499.99)
            case .id: (code, monthly, yearly) = ("IDR", 169_000, 1_699_000)
            case .hi: (code, monthly, yearly) = ("INR", 899, 8_999)
            case .ar: (code, monthly, yearly) = ("SAR", 39.99, 399.99)
            case .ptPT, .es, .it, .fr, .de: (code, monthly, yearly) = ("EUR", 9.99, 99.99)
            }
        }
    }
}
