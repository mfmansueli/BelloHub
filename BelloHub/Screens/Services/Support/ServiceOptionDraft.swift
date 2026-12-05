//
//  ServiceOptionDraft.swift
//  BelloHub
//

import Foundation

/// The New option form while she fills it (D183): a name, a length and a price as text, read the way her language
/// writes numbers. Nothing is an option until `ServiceOptionFormRules` accepts it.
struct ServiceOptionDraft: Equatable, Sendable {
    var name = ""
    var minutes = 30
    var priceText = ""

    init() {}

    init(_ option: ServiceOption, locale: Locale) {
        name = option.name
        minutes = option.minutes
        priceText = PriceInput.text(for: option.priceAmount, locale: locale)
    }
}
