//
//  PhoneNumberValue.swift
//  BelloHub
//

/// A number that was read whole and is valid for its country.
struct PhoneNumberValue: Codable, Hashable, Sendable {
    /// The stored form: plus and ASCII digits.
    let e164: String
    /// The chosen country when it shares the calling code, else the only country the number fits, else none: the code
    /// alone does not name a country (+1, +44).
    let country: String?
    /// What the metadata alone would say.
    let metadataCountry: String?
    /// Digits only, without the plus.
    let callingCode: String
    let kind: PhoneNumberKind
    let national: String
    let international: String
}
