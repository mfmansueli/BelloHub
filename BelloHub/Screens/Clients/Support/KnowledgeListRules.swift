//
//  KnowledgeListRules.swift
//  BelloHub
//

import Foundation

/// How an entry is added to, fixed in or removed from one of the knowledge lists (allergies, sensitivities,
/// preferences, recurring requests). Pure.
enum KnowledgeListRules {
    enum Addition: Equatable, Sendable {
        case added([String])
        /// Only spaces: nothing to add.
        case empty
        /// The list already says this (ignoring case and accents): the entry is not repeated.
        case duplicate
    }

    /// `list` with `text` added at the end, trimmed.
    static func adding(_ text: String, to list: [String]) -> Addition {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return .empty }
        let key = ClientMerger.comparisonKey(trimmed)
        guard !list.contains(where: { ClientMerger.comparisonKey($0) == key }) else { return .duplicate }
        return .added(list + [trimmed])
    }

    /// The list as it is saved after entries were fixed in place (CLI-17): each entry trimmed, the emptied ones
    /// dropped, and a second entry that now says the same as an earlier one (ignoring case and accents) dropped too.
    static func normalized(_ list: [String]) -> [String] {
        var seen = Set<String>()
        return list.compactMap { entry in
            let trimmed = entry.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty, seen.insert(ClientMerger.comparisonKey(trimmed)).inserted else { return nil }
            return trimmed
        }
    }
}
