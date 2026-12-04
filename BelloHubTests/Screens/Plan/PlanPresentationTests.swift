//
//  PlanPresentationTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PlanPresentation")
struct PlanPresentationTests {
    private func offer(_ period: PlanPeriod, _ price: String) -> PlanOffer {
        PlanOffer(
            period: period, displayPrice: price, price: Decimal(string: price) ?? 0,
            priceFormat: FakeSubscriptionProvider.euro
        )
    }

    @Test("The yearly saving is an amount from the store's prices, and it highlights the yearly row")
    func savings() {
        let europe = PlanPresentation(offers: [offer(.monthly, "14.99"), offer(.yearly, "149.99")], state: .none)
        #expect(europe.savingsText == "€29.89")
        #expect(europe.yearlyPerMonthText == "€12.50")
        #expect(europe.highlighted == .yearly)
        #expect(europe.defaultChoice == .yearly)
    }

    @Test("Without both prices, or when the yearly plan saves nothing, nothing is highlighted and monthly is default")
    func noSavings() {
        #expect(PlanPresentation(offers: [offer(.monthly, "14.99")], state: .none).highlighted == nil)
        #expect(PlanPresentation(offers: [], state: .none).defaultChoice == .monthly)
        let dearer = PlanPresentation(offers: [offer(.monthly, "10"), offer(.yearly, "130")], state: .none)
        #expect(dearer.savingsText == nil)
        #expect(dearer.defaultChoice == .monthly)
    }

    @Test("Active and grace states show the member card; What Pro includes lists six different features")
    func member() {
        let active = SubscriptionState.active(period: .monthly, expiresAt: nil, willRenew: true)
        #expect(PlanPresentation(offers: [], state: active).showsMember)
        #expect(PlanPresentation(offers: [], state: .inGracePeriod(period: .yearly, expiresAt: nil)).showsMember)
        #expect(!PlanPresentation(offers: [], state: .unknown).showsMember)
        #expect(!PlanPresentation(offers: [], state: .none).showsMember)
        #expect(PlanPresentation.features.count == 6)
        #expect(Set(PlanPresentation.features.map(\.key)).count == 6)
    }

    @Test("Billing retry offers Update payment instead of the rows; a refund offers the rows again")
    func lapsedStates() {
        let issue = PlanPresentation(offers: [], state: .paymentIssue)
        #expect(!issue.showsChoice && issue.managesSubscription && !issue.showsMember)
        let refunded = PlanPresentation(offers: [], state: .revoked)
        #expect(refunded.showsChoice && !refunded.managesSubscription)
        #expect(PlanPresentation(offers: [], state: .unknown).showsChoice, "the rows load while the store answers")
    }
}
