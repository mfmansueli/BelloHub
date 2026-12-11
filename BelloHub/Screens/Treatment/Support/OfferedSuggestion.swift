//
//  OfferedSuggestion.swift
//  BelloHub
//

import Foundation

/// A new word on one field of the visit, offered once as a suggestion for every client (MR-C16, D297): "Save to
/// suggestions" under the word. Ignoring it leaves the word on this visit only.
struct OfferedSuggestion: Equatable, Sendable {
    let fieldKey: String
    let word: String
}
