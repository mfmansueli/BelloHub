//
//  AddressSuggestion.swift
//  BelloHub
//

import Foundation

/// One address the search offers as she types ("Rua Augusta, 1200" over "Consolação, São Paulo"), before it is looked
/// up (`AddressSearching.resolve`). Plain text: what the map service suggested, nothing of hers.
struct AddressSuggestion: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let subtitle: String

    init(title: String, subtitle: String) {
        self.id = "\(title)|\(subtitle)"
        self.title = title
        self.subtitle = subtitle
    }

    /// The address a suggestion stands for, when the lookup gives no city: the street is the title, the city the first
    /// part of the subtitle that is not a district ("Consolação, São Paulo - SP" → "São Paulo"). Pure.
    func location(city: String?, countryCode: String) -> BusinessLocation {
        let parts = subtitle.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        let fallbackCity = parts.count > 1 ? parts[1] : (parts.first ?? "")
        let named = (city ?? "").trimmingCharacters(in: .whitespaces)
        let cityName = named.isEmpty ? fallbackCity.components(separatedBy: " - ").first ?? fallbackCity : named
        return BusinessLocation(
            street: String(title.prefix(BusinessLocation.streetLimit)),
            city: String(cityName.prefix(BusinessLocation.cityLimit)), countryCode: countryCode
        )
    }
}
