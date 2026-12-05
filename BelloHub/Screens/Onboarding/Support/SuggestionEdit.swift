//
//  SuggestionEdit.swift
//  BelloHub
//

/// What she changed in a suggested service. A name or category she did not touch follows the suggestion (another
/// language, another wording); one she typed, or one she had when the country changed, stays.
struct SuggestionEdit: Equatable, Codable, Sendable {
    var service: DraftService
    var keepsName: Bool
    var keepsCategory: Bool
}
