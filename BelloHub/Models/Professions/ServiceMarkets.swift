//
//  ServiceMarkets.swift
//  BelloHub
//

import Foundation

/// The suggested services of every country (`Resources/Services/service-markets.json`): which techniques exist, which
/// six each country offers per profession, for how long and which start chosen. No words: those are `ServiceNames`.
struct ServiceMarkets: Equatable, Codable, Sendable {
    let concepts: [String: ServiceConcept]
    /// Earlier keys that mean exactly what another key means now.
    let aliases: [String: String]
    let retired: [String: RetiredService]
    /// The country to read for one the catalog does not know, by the app's language.
    let fallbackRegions: [String: String]
    let markets: [String: ServiceMarket]
}
