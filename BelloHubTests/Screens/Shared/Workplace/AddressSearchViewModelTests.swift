//
//  AddressSearchViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("AddressSearchViewModel")
struct AddressSearchViewModelTests {
    @Test("Every letter she types searches in her country")
    func searchesInHerCountry() {
        let search = FakeAddressSearch()
        let model = AddressSearchViewModel(regionCode: "PT", search: search)
        model.query = "Rua"
        model.query = "Rua A"
        #expect(search.queries.map(\.query) == ["Rua", "Rua A"])
        #expect(search.queries.allSatisfy { $0.regionCode == "PT" })
        #expect(model.hasQuery)
    }

    @Test("Offline means the search failed and there is nothing to pick")
    func offline() {
        let search = FakeAddressSearch()
        let model = AddressSearchViewModel(regionCode: "BR", search: search)
        search.failed = true
        #expect(model.isOffline)
        search.suggestions = [AddressSuggestion(title: "Rua Augusta, 1200", subtitle: "São Paulo")]
        #expect(!model.isOffline, "an older answer is still there to pick")
    }

    @Test("Picking gives the address; a lookup that fails says so and gives nothing")
    func pick() async {
        let search = FakeAddressSearch()
        let model = AddressSearchViewModel(regionCode: "BR", search: search)
        let suggestion = AddressSuggestion(title: "Rua Augusta, 1200", subtitle: "Consolação, São Paulo - SP")
        #expect(await model.pick(suggestion) == nil)
        #expect(model.failedToResolve)

        search.resolved = BusinessLocation(street: "Rua Augusta, 1200", city: "São Paulo", countryCode: "BR")
        #expect(await model.pick(suggestion)?.city == "São Paulo")
        #expect(!model.failedToResolve && !model.isResolving)
    }
}
