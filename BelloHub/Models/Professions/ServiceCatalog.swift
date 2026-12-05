//
//  ServiceCatalog.swift
//  BelloHub
//

import Foundation

/// The services the setup suggests. The business country decides which six, their order, their minutes and which start
/// chosen; the app's language decides the words. A professional in Brazil who reads the app in English sees Brazil's
/// six services in English. Pure: the bundle loader is in `Managers/Locale/`.
struct ServiceCatalog: Equatable, Sendable {
    enum LoadError: Error, Equatable {
        case missingResource
    }

    /// The last resort for a country the catalog does not know and for a word a language misses.
    private static let lastRegion = "US"
    private static let lastLocalization = AppLocalization.en.rawValue

    /// The language the names are read in.
    let localization: String
    let markets: ServiceMarkets
    /// By localization.
    let names: [String: ServiceNames]

    /// The country whose list is read: `code` itself, else the one closest to the app's language, else the United
    /// States. Always the same answer for the same question.
    func region(for code: String?) -> String {
        if let code, markets.markets[code] != nil { return code }
        return markets.fallbackRegions[localization] ?? Self.lastRegion
    }

    /// What `profession` is suggested in the country, in its order, each in its category among `categories` (the
    /// profession's, in the app's language).
    func services(
        for profession: ProfessionID, region code: String?, categories: [ServiceCategorySuggestion]
    ) -> [SuggestedService] {
        let region = region(for: code)
        guard let offer = markets.markets[region]?.offer(for: profession) else { return [] }
        return offer.services.compactMap { item in
            guard let concept = markets.concepts[item.key], let name = name(of: item.key, region: region) else {
                return nil
            }
            let category = ServiceCategorySuggestion.resolve(concept.category, in: categories)
            return SuggestedService(
                key: item.key, name: name, categoryKey: category.key, category: category.name, minutes: item.minutes,
                followUpWeeks: concept.followUpWeeks, selected: offer.selected.contains(item.key),
                photos: concept.photos, options: options(of: concept, region: region),
                optionChoice: concept.options == nil ? nil : concept.optionChoice
            )
        }
    }

    /// A concept's options in the app's language. An option no language names is left out, never shown as a key.
    func options(of concept: ServiceConcept, region: String) -> [SuggestedOption] {
        let order = [localization, markets.markets[region]?.localization, Self.lastLocalization].compactMap(\.self)
        return (concept.options ?? []).compactMap { option in
            let name = order.lazy.compactMap { self.names[$0]?.options?[option.key] }.first
            return name.map { SuggestedOption(key: option.key, name: $0, minutes: option.minutes) }
        }
    }

    /// The word for a concept: the app's language (with the country's own wording when it has one), else the country's
    /// own language, else English. Nil only for a key that is not a concept.
    func name(of key: String, region code: String?) -> String? {
        let region = region(for: code)
        let order = [localization, markets.markets[region]?.localization, Self.lastLocalization].compactMap(\.self)
        for language in order {
            if let name = names[language]?.name(of: key, region: region) { return name }
        }
        return nil
    }

    /// The wording `key` takes while another service on screen has its name; nil when it has none.
    func sharedName(of key: String) -> String? {
        names[localization]?.sharedNames[key] ?? names[Self.lastLocalization]?.sharedNames[key]
    }

    /// The key of today for a key of an earlier version.
    func currentKey(_ key: String) -> String {
        markets.aliases[key]?.key ?? key
    }

    func profession(of key: String) -> ProfessionID? {
        markets.concepts[currentKey(key)]?.profession ?? markets.retired[key]?.profession
    }

    /// The minutes an earlier version suggested under `key`; nil for a key it never had.
    func earlierMinutes(of key: String) -> Int? {
        markets.aliases[key]?.earlierMinutes ?? markets.retired[key]?.minutes ?? markets.concepts[key]?.earlierMinutes
    }

    /// The service an earlier version suggested under `key`, with the words and minutes it had: retired, an alias, or a
    /// concept the country does not offer. Nil for a key the catalog never had.
    func earlierService(
        _ key: String, region code: String?, categories: [ServiceCategorySuggestion]
    ) -> SuggestedService? {
        guard let minutes = earlierMinutes(of: key) else { return nil }
        let concept = markets.concepts[currentKey(key)]
        let category = ServiceCategorySuggestion.resolve(
            concept?.category ?? markets.retired[key]?.category, in: categories
        )
        let words = names[localization]?.retired[key] ?? names[Self.lastLocalization]?.retired[key]
        guard let name = words ?? name(of: key, region: code) else { return nil }
        return SuggestedService(
            key: key, name: name, categoryKey: category.key, category: category.name, minutes: minutes,
            followUpWeeks: concept.map(\.followUpWeeks) ?? markets.retired[key]?.followUpWeeks, selected: false,
            photos: concept?.photos ?? markets.retired[key]?.photos ?? false
        )
    }
}
