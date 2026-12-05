//
//  PlanSavings.swift
//  BelloHub
//

import Foundation

/// How much cheaper the yearly plan is than twelve monthly payments, from the **prices StoreKit returns**, so the
/// amount is right in every storefront and never typed in code. It is an amount ("Save €29.89"), never "free" or
/// "2 months free": she pays for the year, the EU lists calling a paid thing free as unfair in every case (UCPD
/// Annex I, 20), and Apple keeps "free" for trials (D178).
enum PlanSavings {
    /// 12 x monthly - yearly, or nil when the yearly plan is not cheaper by at least one percent (a saving of a few
    /// cents is not worth a pill). 12 x 14.99 - 149.99 = 29.89.
    static func annualSavings(monthlyPrice: Decimal, yearlyPrice: Decimal) -> Decimal? {
        let twelveMonths = monthlyPrice * 12
        guard monthlyPrice > 0, yearlyPrice > 0, yearlyPrice < twelveMonths else { return nil }
        let saving = twelveMonths - yearlyPrice
        return saving * 100 >= twelveMonths ? saving : nil
    }

    /// The yearly price spread over twelve months, for the line under "Annual" (smaller than the billed price, as Apple
    /// asks).
    static func monthlyEquivalent(yearlyPrice: Decimal) -> Decimal {
        yearlyPrice / 12
    }

    /// "€29.89", "R$ 78,90", "¥3,200": the saving in the yearly product's own currency format; nil when there is none.
    static func annualSavingsText(monthly: PlanOffer, yearly: PlanOffer) -> String? {
        annualSavings(monthlyPrice: monthly.price, yearlyPrice: yearly.price).map(yearly.formatted)
    }

    /// "€12.50": a month of the yearly plan, in its own currency format.
    static func monthlyEquivalentText(yearly: PlanOffer) -> String {
        yearly.formatted(monthlyEquivalent(yearlyPrice: yearly.price))
    }
}
