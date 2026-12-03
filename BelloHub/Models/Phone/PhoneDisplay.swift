//
//  PhoneDisplay.swift
//  BelloHub
//

/// A stored number as people read it, with no hidden marks.
struct PhoneDisplay: Codable, Hashable, Sendable {
    /// None when the code is shared and the digits do not name one country.
    let country: String?
    let callingCode: String
    let national: String
    let international: String
}
