//
//  PhoneEditResult.swift
//  BelloHub
//

/// What the field shows after an edit. Put the text and the caret back exactly as given.
struct PhoneEditResult: Codable, Hashable, Sendable {
    let text: String
    let start: Int
    let end: Int
    let country: String?
    let chosen: Bool
    /// The text carries its own country code.
    let isInternational: Bool
    /// What the country control shows: the code of the text, else of the country. None shows no code.
    let callingCode: String?
}
