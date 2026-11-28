//
//  FakeAddressSearch.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// `AddressSearching` with fixed answers: records each query and resolves with `resolved`, or throws when it is nil.
@MainActor
final class FakeAddressSearch: AddressSearching {
    var suggestions: [AddressSuggestion] = []
    var failed = false
    var resolved: BusinessLocation?
    private(set) var queries: [(query: String, regionCode: String)] = []

    struct NotFound: Error {}

    func search(_ query: String, regionCode: String) {
        queries.append((query, regionCode))
    }

    func resolve(_ suggestion: AddressSuggestion, regionCode: String) async throws -> BusinessLocation {
        guard let resolved else { throw NotFound() }
        return resolved
    }
}
