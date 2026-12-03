//
//  PhoneEntry.swift
//  BelloHub
//

/// A typed text and the country beside it.
struct PhoneEntry: Hashable, Sendable {
    let text: String
    let country: String?

    init(_ text: String, country: String?) {
        self.text = text
        self.country = country
    }
}
