//
//  ServiceCatalog+Bundle.swift
//  BelloHub
//

import Foundation

extension ServiceCatalog {
    /// Loads the shipped suggestions: the countries, and the names in all fourteen localizations (a missing word reads
    /// the country's own language, then English). Reading the bundle is IO, which is why this is in `Managers/`.
    static func loadBundled(localization: AppLocalization, in bundle: Bundle = .main) throws -> ServiceCatalog {
        let markets: ServiceMarkets = try decode("service-markets", in: bundle)
        var names: [String: ServiceNames] = [:]
        for language in AppLocalization.allCases {
            names[language.rawValue] = try? decode("service-names-\(language.rawValue)", in: bundle)
        }
        guard names[AppLocalization.en.rawValue] != nil else { throw LoadError.missingResource }
        return ServiceCatalog(localization: localization.rawValue, markets: markets, names: names)
    }

    private static func decode<Value: Decodable>(_ resource: String, in bundle: Bundle) throws -> Value {
        guard let url = bundle.url(forResource: resource, withExtension: "json") else {
            throw LoadError.missingResource
        }
        return try JSONDecoder().decode(Value.self, from: Data(contentsOf: url))
    }
}
