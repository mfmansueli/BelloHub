//
//  AddressSuggestionTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("AddressSuggestion")
struct AddressSuggestionTests {
    @Test("The street is the title; the lookup's city wins over the subtitle")
    func lookupCity() {
        let suggestion = AddressSuggestion(title: "Rua Augusta, 1200", subtitle: "Consolação, São Paulo - SP")
        let location = suggestion.location(city: "São Paulo", countryCode: "BR")
        #expect(location.street == "Rua Augusta, 1200" && location.city == "São Paulo" && location.countryCode == "BR")
        #expect(location.visibility == .confirmedClients, "only confirmed clients see the address by default")
    }

    @Test("With no city from the lookup, the city is the subtitle part after the district, without the state")
    func subtitleCity() {
        let district = AddressSuggestion(title: "Rua Augusta, 1200", subtitle: "Consolação, São Paulo - SP")
        #expect(district.location(city: nil, countryCode: "BR").city == "São Paulo")
        let cityOnly = AddressSuggestion(title: "Via Roma 10", subtitle: "Milano")
        #expect(cityOnly.location(city: " ", countryCode: "IT").city == "Milano")
    }

    @Test("Long names are cut at the page's limits")
    func limits() {
        let long = AddressSuggestion(
            title: String(repeating: "a", count: 300), subtitle: String(repeating: "b", count: 300)
        )
        let location = long.location(city: nil, countryCode: "BR")
        #expect(location.street.count == BusinessLocation.streetLimit)
        #expect(location.city.count == BusinessLocation.cityLimit)
    }
}
