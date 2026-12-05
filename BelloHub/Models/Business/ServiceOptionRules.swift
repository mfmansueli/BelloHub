//
//  ServiceOptionRules.swift
//  BelloHub
//

import Foundation

/// The rules of the options inside a service (D183), with one owner for each: which options a visit uses, whether a
/// choice is allowed, the composed name, the time and the price. Pure. The server repeats the name, time and choice
/// rules in `functions/src/lib/serviceOptions.ts`, and the shared rules fixture keeps the two the same.
enum ServiceOptionRules {
    /// The most options a service may have; the server refuses more (`contracts/profile.ts`).
    static let maximumOptions = 20

    /// Between the service name and its options, and between two options: "Laser hair removal: Underarm + Upper lip".
    /// Plain punctuation, the same in every language, because the server writes the same name in its e-mails.
    static let nameSeparator = ": "
    static let optionSeparator = " + "

    /// The service's options in her order. Empty for a plain service.
    static func options(of service: Service) -> [ServiceOption] {
        (service.options ?? []).sorted { ($0.position, $0.name) < ($1.position, $1.name) }
    }

    static func hasOptions(_ service: Service) -> Bool {
        !(service.options ?? []).isEmpty
    }

    /// How many options the client picks: one unless she chose "one or more".
    static func choice(of service: Service) -> OptionChoice {
        service.optionChoice ?? .one
    }

    /// The options of `service` among `ids`, in her order; ids it does not have are left out.
    static func chosen(_ ids: some Collection<UUID>, of service: Service) -> [ServiceOption] {
        let wanted = Set(ids)
        return options(of: service).filter { wanted.contains($0.id) }
    }

    /// Whether `ids` is an allowed choice: none for a plain service; for a service with options, at least one, each
    /// of them its own, no repeats, and only one when she asks for one.
    static func isValidChoice(_ ids: [UUID], for service: Service) -> Bool {
        guard hasOptions(service) else { return ids.isEmpty }
        guard !ids.isEmpty, Set(ids).count == ids.count, chosen(ids, of: service).count == ids.count else {
            return false
        }
        return choice(of: service) == .oneOrMore || ids.count == 1
    }

    /// The visit's service name: the service alone, or "Service: Option + Option" in her order of the options.
    static func composedName(_ service: Service, chosen: [ServiceOption]) -> String {
        composedName(serviceName: service.name, optionNames: chosen.sorted { $0.position < $1.position }.map(\.name))
    }

    static func composedName(serviceName: String, optionNames: [String]) -> String {
        optionNames.isEmpty ? serviceName
            : serviceName + nameSeparator + optionNames.joined(separator: optionSeparator)
    }

    /// One person's minutes: the chosen options added up, or the service's own minutes (`VisitDuration`).
    static func minutes(_ service: Service, chosen: [ServiceOption]) -> Int {
        VisitDuration.serviceMinutes(serviceMinutes: service.durationMinutes, optionMinutes: chosen.map(\.minutes))
    }

    /// The shortest visit the service can be booked as: its shortest option, or its own minutes.
    static func shortestMinutes(_ service: Service) -> Int {
        VisitDuration.shortestMinutes(
            serviceMinutes: service.durationMinutes, optionMinutes: (service.options ?? []).map(\.minutes)
        )
    }

    /// One person's price, before the display rule: the chosen options' prices added up (nil when none of them has
    /// one), or the service's own price without options.
    static func price(_ service: Service, chosen: [ServiceOption]) -> Decimal? {
        guard hasOptions(service) else { return service.priceAmount }
        let amounts = chosen.compactMap(\.priceAmount)
        return amounts.isEmpty ? nil : amounts.reduce(Decimal.zero, +)
    }

    /// The "from" price: the lowest option price, or the service's own price without options.
    static func fromPrice(_ service: Service) -> Decimal? {
        guard hasOptions(service) else { return service.priceAmount }
        return (service.options ?? []).compactMap(\.priceAmount).min()
    }

    /// How the service's price reads in a list: a service with options shows "from" its lowest option, unless she
    /// hides the price or gives it on request.
    static func priceLabel(_ service: Service) -> PriceLabel {
        guard hasOptions(service) else {
            return Pricing.label(amount: service.priceAmount, display: service.priceDisplay)
        }
        switch service.priceDisplay {
        case .hide, .onRequest: return Pricing.label(amount: nil, display: service.priceDisplay)
        case .show, .startingFrom:
            return fromPrice(service).map(PriceLabel.startingFrom) ?? Pricing.label(amount: nil, display: .show)
        }
    }

    /// The options as the visit keeps them. Nil for a plain service, so older visits and new ones read the same.
    static func snapshot(_ chosen: [ServiceOption]) -> [AppointmentServiceOption]? {
        chosen.isEmpty ? nil : chosen.sorted { $0.position < $1.position }.map {
            AppointmentServiceOption(optionID: $0.id, name: $0.name, minutes: $0.minutes, priceAmount: $0.priceAmount)
        }
    }
}
