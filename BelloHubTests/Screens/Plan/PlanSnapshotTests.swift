//
//  PlanSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The Pro screen's pieces (D178) in every snapshot cell (`ComponentSnapshot`): the hero with each door's line, the
/// benefit lines, the Annual and Monthly rows with each market's storefront prices as the App Store writes them
/// (rupiah, lira and rupees are the longest), and the member card.
@MainActor
@Suite("Plan snapshots")
struct PlanSnapshotTests {
    @Test("The hero fits in every language, theme, text size and width")
    func hero() async {
        await ComponentSnapshot("PlanHero")
            .state("forms door") { _ in PlanHero(line: .forms, density: .regular) }
            .state("registration limit, tight") { _ in PlanHero(line: .limitReached(limit: 10), density: .tight) }
            .state("More, 6 left") { _ in
                PlanHero(line: Self.allowance(used: 4).map(PlanStatusLine.allowance), density: .compact)
            }
            .state("More, 5 new clients and a large sum, tight") { context in
                PlanHero(
                    line: Self.allowance(used: 10, held: 5, context).map(PlanStatusLine.allowance), density: .tight
                )
            }
            .state("payment failed") { _ in PlanHero(line: .paymentIssue, density: .regular) }
            .sweep()
    }

    @Test("The benefit lines fit in every language, theme, text size and width")
    func benefits() async {
        await ComponentSnapshot("PlanBenefitList")
            .state("forms door") { _ in PlanBenefitList(benefits: PlanBenefit.ordered(for: .forms)) }
            .state("welcome, with details") { _ in
                PlanBenefitList(benefits: PlanBenefit.ordered(for: .plan), showsDetails: true)
            }
            .sweep()
    }

    @Test("The plan rows fit in every language, theme, text size and width")
    func periods() async {
        await ComponentSnapshot("PlanPeriodChoice")
            .state("annual chosen, regular") { context in
                let presentation = PlanPresentation(offers: Self.offers(context), state: .none)
                return PlanPeriodChoice(
                    offers: presentation.offers, isLoading: false, choice: .yearly,
                    savingsText: presentation.savingsText, yearlyPerMonthText: presentation.yearlyPerMonthText,
                    onChoose: { _ in }
                )
            }
            .state("monthly chosen, tight") { context in
                let presentation = PlanPresentation(offers: Self.offers(context), state: .none)
                return PlanPeriodChoice(
                    offers: presentation.offers, isLoading: false, choice: .monthly,
                    savingsText: presentation.savingsText, yearlyPerMonthText: presentation.yearlyPerMonthText,
                    density: .tight, onChoose: { _ in }
                )
            }
            .sweep()
    }

    @Test("The member card fits in every language, theme, text size and width")
    func memberCard() async {
        await ComponentSnapshot("PlanMemberCard")
            .state("annual, renews") { context in
                Self.card(.active(period: .yearly, expiresAt: Self.renewal, willRenew: true),
                          business: "Studio Marina Silva", context)
            }
            .state("monthly, ends, long business name") { context in
                Self.card(.active(period: .monthly, expiresAt: Self.renewal, willRenew: false),
                          business: "Espaço de Beleza e Estética Avançada Mariana Albuquerque", context)
            }
            .state("payment problem, no business name") { context in
                Self.card(.inGracePeriod(period: .yearly, expiresAt: Self.renewal), business: nil, context)
            }
            .sweep()
    }

    // MARK: - Helpers

    private static let renewal = Date(timeIntervalSince1970: 1_827_921_600)
    private static let since = Date(timeIntervalSince1970: 1_796_385_600)

    private static func card(_ state: SubscriptionState, business: String?, _ context: SnapshotContext) -> some View {
        let membership = PlanMembership(state: state, since: since)
        let period = membership.map { String(localized: $0.period.label.localized(in: context.locale)) } ?? ""
        return PlanMemberCard(
            period: period, businessName: business, detail: membership?.detail(locale: context.locale)
        )
    }

    private static func allowance(used: Int) -> PlanAllowance? {
        PlanAllowance(
            usage: RegistrationUsage(quota: RegistrationQuota(ledgerCount: used, hasActivePlan: false)),
            state: .none, mode: .plan
        )
    }

    /// All used and `held` new clients waiting (D61), with the market's large sum.
    private static func allowance(used: Int, held: Int, _ context: SnapshotContext) -> PlanAllowance? {
        let market = HomeCardsSnapshotTests.market(context)
        return PlanAllowance(
            usage: RegistrationUsage(quota: RegistrationQuota(ledgerCount: used, hasActivePlan: false)),
            state: .none, mode: .plan, held: HomeCardsSnapshotTests.held(count: held, value: market.large, context)
        )
    }

    /// The storefront writes the prices in its currency and the device's format; a plausible plan price per market.
    private static func offers(_ context: SnapshotContext) -> [PlanOffer] {
        let store = Storefront(context.localization)
        let format = Decimal.FormatStyle.Currency(code: store.code).locale(context.locale)
        return [
            PlanOffer(
                period: .monthly, displayPrice: store.monthly.formatted(format), price: store.monthly,
                priceFormat: format
            ),
            PlanOffer(
                period: .yearly, displayPrice: store.yearly.formatted(format), price: store.yearly, priceFormat: format
            )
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
            case .ptPT, .es, .it, .fr, .de: (code, monthly, yearly) = ("EUR", 14.99, 149.99)
            }
        }
    }
}
