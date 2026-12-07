//
//  TagMerge.swift
//  BelloHub
//

import Foundation

/// What merging a copy of a tag into the one she keeps changes on a client (D211): the copy becomes the kept tag, once.
/// Nil when the client does not carry the copy.
enum TagMerge {
    static func client(_ client: Client, from extra: UUID, to kept: UUID, now: Date) -> Client? {
        guard client.tagIDs.contains(extra) else { return nil }
        var changed = client
        changed.tagIDs = ServiceMerge.replacing(extra, with: kept, in: client.tagIDs)
        changed.updatedAt = now
        return changed
    }
}
