//
//  SuggestedOption.swift
//  BelloHub
//

/// An option of a suggested service in the app's language ("Underarms", 15 minutes). It has no price: the price is
/// hers to type.
struct SuggestedOption: Hashable, Codable, Sendable {
    let key: String
    let name: String
    let minutes: Int
}
