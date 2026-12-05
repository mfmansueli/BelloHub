//
//  ServiceAlias.swift
//  BelloHub
//

/// An earlier key that means what another key means now. Its own minutes (and its words, `ServiceNames.retired`) are
/// kept for a setup started before, where the country does not offer today's service or she had chosen both.
struct ServiceAlias: Equatable, Codable, Sendable {
    /// Today's key.
    let key: String
    let earlierMinutes: Int
}
