//
//  UITestAddressSearch.swift
//  BelloHub
//

#if DEBUG
import Foundation
import Observation

/// The address search of a UI-test launch: no network, two fixed addresses for any query, so a test types a few letters
/// and taps a known row (`addressSearch.result.0`).
@MainActor
@Observable
final class UITestAddressSearch: AddressSearching {
    private(set) var suggestions: [AddressSuggestion] = []
    private(set) var failed = false

    static let addresses = [
        AddressSuggestion(title: "Rua Augusta, 1200", subtitle: "Consolação, São Paulo - SP"),
        AddressSuggestion(title: "Avenida Paulista, 900", subtitle: "Bela Vista, São Paulo - SP")
    ]

    func search(_ query: String, regionCode: String) {
        suggestions = query.trimmingCharacters(in: .whitespaces).isEmpty ? [] : Self.addresses
    }

    func resolve(_ suggestion: AddressSuggestion, regionCode: String) async throws -> BusinessLocation {
        suggestion.location(city: nil, countryCode: regionCode)
    }
}
#endif
