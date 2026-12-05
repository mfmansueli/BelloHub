//
//  PlanPresentation.swift
//  BelloHub
//

import Foundation

/// What the Plan screen derives from the store's answer: the saving on the yearly plan and a month of it (from the
/// store's prices, D178), which period is highlighted, and which layout shows (the offer or her member card). Pure, so
/// the arithmetic and the rules are tested without StoreKit.
struct PlanPresentation: Equatable, Sendable {
    let offers: [PlanOffer]
    let state: SubscriptionState

    private var monthly: PlanOffer? { offers.first { $0.period == .monthly } }
    private var yearly: PlanOffer? { offers.first { $0.period == .yearly } }

    /// "€29.89": 12 monthly payments minus the yearly price, in the store's currency; nil when the yearly plan is not
    /// cheaper.
    var savingsText: String? {
        guard let monthly, let yearly else { return nil }
        return PlanSavings.annualSavingsText(monthly: monthly, yearly: yearly)
    }

    /// "€12.50": a month of the yearly plan, for the line under "Annual".
    var yearlyPerMonthText: String? {
        yearly.map(PlanSavings.monthlyEquivalentText)
    }

    /// The yearly plan is highlighted whenever it saves something; otherwise nothing is.
    var highlighted: PlanPeriod? {
        savingsText == nil ? nil : .yearly
    }

    /// The period a new buyer starts on: the highlighted one, else monthly.
    var defaultChoice: PlanPeriod { highlighted ?? .monthly }

    var isActive: Bool { state.hasActivePlan }

    /// Her member card in place of the offer: a plan runs (also while Apple retries a payment with access kept).
    var showsMember: Bool { state.hasActivePlan }

    /// The monthly and yearly rows: while she can subscribe, and while the store has not answered yet.
    var showsChoice: Bool { state.canSubscribe || state == .unknown }

    /// Without access because Apple retries her payment: the main action is Update payment (in her Apple Account),
    /// not buying again.
    var managesSubscription: Bool { state == .paymentIssue }

    /// Everything Pro includes, for "What Pro includes" (D33: identical on both periods), in display order.
    static let features: [LocalizedStringResource] = [
        "plan.feature.unlimited", "plan.feature.forms", "plan.feature.booking", "plan.feature.followUps",
        "plan.feature.photos", "plan.feature.records"
    ]
}
