//
//  AddressSearchManager.swift
//  BelloHub
//

import Foundation
import MapKit
import Observation

/// `AddressSearching` on MapKit: `MKLocalSearchCompleter` for the suggestions (addresses only, kept to her country
/// once its area is known) and `MKLocalSearch` for the address a suggestion stands for. The country's area is looked
/// up once per country with a search for its name, so a "Rua Augusta" in Lisbon does not lead for a professional in
/// São Paulo.
@MainActor
@Observable
final class AddressSearchManager: NSObject, AddressSearching {
    private(set) var suggestions: [AddressSuggestion] = []
    private(set) var failed = false

    @ObservationIgnored private let completer = MKLocalSearchCompleter()
    @ObservationIgnored private var countryAreas: [String: MKCoordinateRegion] = [:]
    @ObservationIgnored private var areaTask: Task<Void, Never>?
    @ObservationIgnored private var completions: [String: MKLocalSearchCompletion] = [:]

    override init() {
        super.init()
        completer.resultTypes = .address
        completer.delegate = self
    }

    /// The real search, or the canned one a UI test needs (no network in UI tests).
    static func make() -> any AddressSearching {
        #if DEBUG
        if LaunchOptions.current.isUITesting { return UITestAddressSearch() }
        #endif
        return AddressSearchManager()
    }

    // MARK: - AddressSearching

    func search(_ query: String, regionCode: String) {
        failed = false
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            completer.cancel()
            suggestions = []
            return
        }
        if let area = countryAreas[regionCode] {
            completer.region = area
            completer.regionPriority = .required
        } else {
            lookUpArea(of: regionCode)
        }
        completer.queryFragment = trimmed
    }

    func resolve(_ suggestion: AddressSuggestion, regionCode: String) async throws -> BusinessLocation {
        guard let completion = completions[suggestion.id] else {
            return suggestion.location(city: nil, countryCode: regionCode)
        }
        let request = MKLocalSearch.Request(completion: completion)
        request.resultTypes = .address
        let response = try await MKLocalSearch(request: request).start()
        let city = response.mapItems.first?.addressRepresentations?.cityName
        return suggestion.location(city: city, countryCode: regionCode)
    }

    // MARK: - Private

    /// The area of a country, once: a search for its name in English, which the map service always understands.
    private func lookUpArea(of regionCode: String) {
        guard areaTask == nil else { return }
        let name = Locale(identifier: "en").localizedString(forRegionCode: regionCode) ?? regionCode
        areaTask = Task { [weak self] in
            let request = MKLocalSearch.Request()
            request.naturalLanguageQuery = name
            request.resultTypes = .address
            let area = try? await MKLocalSearch(request: request).start().boundingRegion
            guard let self else { return }
            self.areaTask = nil
            guard let area else { return }
            self.countryAreas[regionCode] = area
            self.completer.region = area
            self.completer.regionPriority = .required
            // Ask again inside the country.
            let fragment = self.completer.queryFragment
            self.completer.queryFragment = ""
            self.completer.queryFragment = fragment
        }
    }

    fileprivate func received(_ results: [MKLocalSearchCompletion]) {
        var byID: [String: MKLocalSearchCompletion] = [:]
        suggestions = results.prefix(8).map { result in
            let suggestion = AddressSuggestion(title: result.title, subtitle: result.subtitle)
            byID[suggestion.id] = result
            return suggestion
        }
        completions = byID
        failed = false
    }

    fileprivate func receivedFailure() {
        suggestions = []
        failed = true
    }
}

extension AddressSearchManager: MKLocalSearchCompleterDelegate {
    /// The completer calls back on the main thread (it is created there); the results are read there too.
    nonisolated func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        MainActor.assumeIsolated { received(self.completer.results) }
    }

    nonisolated func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: any Error) {
        MainActor.assumeIsolated { receivedFailure() }
    }
}
