//
//  PhoneCountry.swift
//  BelloHub
//

/// A country a number can be of, from the numbering metadata. Not the business country (`RegionPreset`).
struct PhoneCountry: Codable, Hashable, Identifiable, Sendable {
    /// ISO 3166-1 alpha-2.
    let code: String
    /// Digits only, without the plus. Several countries can share one.
    let callingCode: String

    var id: String { code }

    private enum CodingKeys: String, CodingKey {
        case code = "country"
        case callingCode
    }
}
