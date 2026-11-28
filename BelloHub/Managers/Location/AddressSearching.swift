//
//  AddressSearching.swift
//  BelloHub
//

import Foundation

/// Address autocomplete for "Where do you see clients?" (D115): suggestions as she types, addresses only, in her
/// country first, and the address a suggestion stands for. Behind a protocol so the screens never import MapKit and
/// tests and UI tests use a fake. The query goes to Apple's map service; it is her business address, never a client's.
@MainActor
protocol AddressSearching: AnyObject {
    /// The suggestions for the last query, newest first; empty while nothing matches.
    var suggestions: [AddressSuggestion] { get }
    /// Whether the last query failed (offline): the screen offers typing the address instead.
    var failed: Bool { get }
    /// Starts a search for `query` in the country `regionCode` (ISO 3166-1 alpha-2). An empty query clears it.
    func search(_ query: String, regionCode: String)
    /// The address a suggestion stands for. Throws when the map service cannot say.
    func resolve(_ suggestion: AddressSuggestion, regionCode: String) async throws -> BusinessLocation
}
