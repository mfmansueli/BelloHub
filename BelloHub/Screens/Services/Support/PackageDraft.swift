//
//  PackageDraft.swift
//  BelloHub
//

import Foundation

/// The New package form while she fills it (D184): which service, how many sessions, how often, the price as text
/// (read the way her language writes numbers) and how the price shows. Nothing is a package until `PackageRules`
/// accepts it.
struct PackageDraft: Equatable, Sendable {
    var serviceID: UUID?
    var sessions = 10
    var intervalWeeks = 1
    var priceText = ""
    var priceDisplay = PriceDisplay.show
    var isActive = true

    init() {}

    init(_ package: Service, locale: Locale) {
        serviceID = package.package?.serviceID
        sessions = package.package?.sessions ?? sessions
        intervalWeeks = package.package?.intervalWeeks ?? intervalWeeks
        priceText = PriceInput.text(for: package.priceAmount, locale: locale)
        priceDisplay = package.priceDisplay
        isActive = package.isActive
    }
}
