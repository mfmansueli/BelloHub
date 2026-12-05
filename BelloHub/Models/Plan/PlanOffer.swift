//
//  PlanOffer.swift
//  BelloHub
//

import Foundation

/// One purchasable product as the store describes it: the **localized** price StoreKit returns (`displayPrice`),
/// never a price typed in code (D33), plus the decimal value `PlanSavings` compares and the product's own currency
/// format (`Product.priceFormatStyle`), so an amount the app works out (the yearly saving, a month of the yearly plan)
/// is written the way the storefront writes its prices.
struct PlanOffer: Hashable, Identifiable, Sendable {
    let period: PlanPeriod
    /// "R$ 39,90", "€14.99": written by the storefront, shown as is.
    let displayPrice: String
    let price: Decimal
    /// The storefront's currency and number format.
    let priceFormat: Decimal.FormatStyle.Currency

    var id: PlanPeriod { period }

    /// `amount` in this product's currency format, rounded the way the storefront rounds its prices (two decimals for
    /// the euro, none for the yen).
    func formatted(_ amount: Decimal) -> String {
        amount.formatted(priceFormat)
    }
}
