//
//  DuplicateGroup.swift
//  BelloHub
//

import Foundation

/// Two or more copies of one service or tag (the same name, D211): the one that stays and the ones merged into it.
struct DuplicateGroup<Item: Identifiable & Hashable & Sendable>: Identifiable, Hashable, Sendable
where Item.ID == UUID {
    let kept: Item
    let extras: [Item]

    var id: UUID { kept.id }

    /// The same while the same copies exist: "Keep both" is remembered by it, and a new copy asks again.
    var key: String {
        ([kept.id] + extras.map(\.id)).map(\.uuidString).sorted().joined(separator: ",")
    }
}
