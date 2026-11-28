//
//  AddressSearchViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The address search sheet (D115): the text she types, the suggestions for it, and the address she picks, in her
/// country. The search is a Manager behind `AddressSearching`; tests pass a fake.
@MainActor
@Observable
final class AddressSearchViewModel {
    var query = "" {
        didSet { search.search(query, regionCode: regionCode) }
    }
    private(set) var isResolving = false
    private(set) var failedToResolve = false

    let regionCode: String
    private let search: any AddressSearching

    init(regionCode: String, search: any AddressSearching = AddressSearchManager.make()) {
        self.regionCode = regionCode
        self.search = search
    }

    var suggestions: [AddressSuggestion] { search.suggestions }

    /// The search failed (offline) and there is nothing to pick.
    var isOffline: Bool { search.failed && suggestions.isEmpty }

    var hasQuery: Bool { !query.trimmingCharacters(in: .whitespaces).isEmpty }

    /// The address a suggestion stands for; nil (with `failedToResolve`) when the map service could not say.
    func pick(_ suggestion: AddressSuggestion) async -> BusinessLocation? {
        guard !isResolving else { return nil }
        isResolving = true
        failedToResolve = false
        defer { isResolving = false }
        do {
            return try await search.resolve(suggestion, regionCode: regionCode)
        } catch {
            failedToResolve = true
            return nil
        }
    }
}
