//
//  ServiceSearch.swift
//  BelloHub
//

import Foundation

/// The search over her services, the same on the Services list and in every service chooser of the app (D182). It
/// shows once the list is long (`ChoiceSearch.threshold`, 8, as on the booking page), and a word matches a service's
/// name, its category or the name of one of its options ("underarm" finds "Laser hair removal"), ignoring case and
/// accents (`ChoiceSearch.matches`). Pure.
enum ServiceSearch {
    static func showsSearch(serviceCount: Int) -> Bool {
        ChoiceSearch.showsSearch(optionCount: serviceCount)
    }

    /// Whether `service` matches `query`. An empty query matches every service.
    static func matches(_ service: Service, query: String) -> Bool {
        ChoiceSearch.matches([service.name, service.category] + (service.options ?? []).map(\.name), query: query)
    }

    /// The services that match `query`, in the order given.
    static func filter(_ services: [Service], query: String) -> [Service] {
        services.filter { matches($0, query: query) }
    }
}
