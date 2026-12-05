//
//  ProductUnit.swift
//  BelloHub
//

import Foundation

/// The units a product's amount offers (D163, R8). Her words: what is chosen is written in the product's text.
enum ProductUnit: String, CaseIterable, Identifiable {
    case milliliters
    case grams
    case drops
    case units

    var id: String { rawValue }

    /// Short, one word: the amount is read back by its last word.
    var title: LocalizedStringResource {
        switch self {
        case .milliliters: "productUnit.milliliters"
        case .grams: "productUnit.grams"
        case .drops: "productUnit.drops"
        case .units: "productUnit.units"
        }
    }

    /// The word beside 1: "1 drop". A symbol has one form.
    var one: LocalizedStringResource {
        switch self {
        case .milliliters, .grams: title
        case .drops: "productUnit.drops.one"
        case .units: "productUnit.units.one"
        }
    }

    /// The unit's word beside this amount.
    func word(beside amount: Decimal, locale: Locale) -> String {
        (amount == 1 ? one : title).resolved(in: locale)
    }

    /// The unit's word beside an amount that changed. A word that is none of the units (a record written in another
    /// language) stays as it is.
    static func word(_ word: String, beside amount: Decimal, locale: Locale) -> String {
        let unit = allCases.first {
            $0.title.resolved(in: locale) == word || $0.one.resolved(in: locale) == word
        }
        return unit?.word(beside: amount, locale: locale) ?? word
    }
}
