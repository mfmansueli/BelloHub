//
//  OnboardingServiceRow.swift
//  BelloHub
//

import Foundation

/// One service of the Services step, as it would be saved.
struct OnboardingServiceRow: Identifiable, Equatable, Sendable {
    enum Source: Hashable, Sendable {
        /// A service she created.
        case own(UUID)
        /// A suggestion she edited that her lists no longer have (another country, a profession turned off).
        case kept(String)
        /// A suggestion of her lists, by key.
        case suggestion(String)
    }

    let source: Source
    let service: DraftService
    /// The suggestion as her country offers it; nil for her own and kept ones.
    let suggestion: SuggestedService?
    let isChosen: Bool

    /// For accessibility identifiers and lists: stable, and never her words.
    var id: String {
        switch source {
        case .own(let id): id.uuidString
        case .kept(let key), .suggestion(let key): key
        }
    }

    /// Hers, not (or no longer) a suggestion: the row says so and the sheet can remove it.
    var isHers: Bool { suggestion == nil }

    /// The key of the suggestion it comes from.
    var key: String? {
        switch source {
        case .own: nil
        case .kept(let key), .suggestion(let key): key
        }
    }
}
