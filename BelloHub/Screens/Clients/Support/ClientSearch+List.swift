//
//  ClientSearch+List.swift
//  BelloHub
//

import Foundation

extension ClientSearch {
    /// The list entries that match `query`; all of them for an empty query. Order is kept.
    static func filter(_ entries: [ClientListEntry], query: String, tags: [Tag]) -> [ClientListEntry] {
        filter(entries, query: query, tags: tags, client: \.client)
    }

    /// The archived clients a search on another chip would have found. None for an empty query or on the Archived
    /// chip itself: archived people only come up when she is looking for someone.
    static func archivedMatches(
        _ entries: [ClientListEntry], filter chip: ClientListFilter, query: String, tags: [Tag]
    ) -> [ClientListEntry] {
        guard chip != .archived, !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return [] }
        return filter(ClientListFilter.archived.apply(to: entries), query: query, tags: tags)
    }
}
