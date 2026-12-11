//
//  VisitNewWords.swift
//  BelloHub
//

import Foundation

/// The words she added with "New option" on this visit only (D297): they stay in their field's list as chips for this
/// visit, first, and the newest is offered once as a suggestion for every client ("Save to suggestions" under it).
/// Ignoring the offer leaves the word on this visit only.
struct VisitNewWords: Equatable, Sendable {
    /// "Save to suggestions" for one word on one field.
    struct Offer: Equatable, Sendable {
        let fieldKey: String
        let word: String
    }

    var offer: Offer?
    /// Per field key, in the order she added them.
    var words: [String: [String]] = [:]
}
