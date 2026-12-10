//
//  ServicePriceLine.swift
//  BelloHub
//

import Foundation

/// What the price of a service reads inside the app, for her: the Services list and the one service chooser (N1). It
/// follows the page's reading (`ServiceOptionRules.priceLabel`: a service with options reads "from" its lowest option)
/// with two differences, because she reads it and not a client:
/// - a value kept under "Don't show" is hers, so it shows (without one, only the time does);
/// - a service still waiting for its value (`ServiceValue.isMissing`) shows no price words: the list carries the
///   "No price yet" chip, and the chooser never warns about price.
enum ServicePriceLine: Equatable, Sendable {
    /// No price words.
    case none
    case exact(Decimal)
    case startingFrom(Decimal)
    case onRequest

    init(_ service: Service) {
        if ServiceValue.isMissing(service) {
            self = .none
            return
        }
        if service.priceDisplay == .hide {
            let amount = ServiceOptionRules.fromPrice(service)
            let hasOptions = ServiceOptionRules.hasOptions(service)
            self = amount.map { hasOptions ? .startingFrom($0) : .exact($0) } ?? .none
            return
        }
        switch ServiceOptionRules.priceLabel(service) {
        case .hidden: self = .none
        case .exact(let amount): self = .exact(amount)
        case .startingFrom(let amount): self = .startingFrom(amount)
        case .onRequest: self = .onRequest
        }
    }

    /// "$150", "From $40", "On request", or nil for no price words.
    func words(formatters: Formatters, locale: Locale) -> String? {
        switch self {
        case .none:
            nil
        case .exact(let amount):
            formatters.money(amount)
        case .startingFrom(let amount):
            LocalizedStringResource("services.price.from", defaultValue: "From \(formatters.money(amount))")
                .resolved(in: locale)
        case .onRequest:
            LocalizedStringResource("services.price.onRequest").resolved(in: locale)
        }
    }
}
