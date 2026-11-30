//
//  RemovalRequest.swift
//  BelloHub
//

import Foundation

/// Archive or delete asked about one item (a swipe, a menu, a sheet's button): what `removalDialog` asks about.
struct RemovalRequest<Item: Identifiable>: Identifiable {
    enum Kind: Hashable, Sendable {
        /// Hidden from the lists and suggestions, kept to restore.
        case archive
        /// Gone from her list; what was already written with it stays.
        case delete
    }

    let item: Item
    let kind: Kind

    var id: String { "\(kind)-\(item.id)" }

    static func archive(_ item: Item) -> RemovalRequest { RemovalRequest(item: item, kind: .archive) }
    static func delete(_ item: Item) -> RemovalRequest { RemovalRequest(item: item, kind: .delete) }
}

extension ConfirmationAnchor {
    /// The row below marked with `key(item)` asks about a removal of `item` (a swipe, a long-press menu item).
    static func removalRow<Item: Identifiable, Key: Hashable>(_ key: @escaping (Item) -> Key) -> ConfirmationAnchor {
        .row { (request: RemovalRequest<Item>) in key(request.item) }
    }
}
