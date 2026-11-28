//
//  ConfirmationAnchor.swift
//  BelloHub
//

import SwiftUI

/// Where a question about an item opens (`anchoredConfirmation(_:item:anchor:actions:message:)`): on iOS 26 it is a
/// popover whose arrow points at the view that carries it.
struct ConfirmationAnchor {
    /// The id of the row that carries the question about an item (`confirmationRow(_:)`); nil asks from the control.
    let rowKey: ((Any) -> AnyHashable?)?

    /// From the view the modifier is on: the control that asks (a sheet's Delete button, the Sign out row).
    static var control: ConfirmationAnchor { ConfirmationAnchor(rowKey: nil) }

    /// From the row below marked with the item's own `id`: a swipe, a long-press menu item or the edit-mode minus
    /// asked, and that button is gone by the time the question shows, so the arrow points at the row being acted on.
    static var row: ConfirmationAnchor {
        ConfirmationAnchor { item in (item as? any Identifiable).map { identity($0) } }
    }

    /// From the row below marked with `key(item)`: a list whose rows are keyed by something else than the item's id
    /// (a choice list of words, where the row is the word and the item the saved option behind it).
    static func row<Item, Key: Hashable>(_ key: @escaping (Item) -> Key) -> ConfirmationAnchor {
        ConfirmationAnchor { item in (item as? Item).map { AnyHashable(key($0)) } }
    }

    /// An item's own id; a generic function, because `any Identifiable` reads the class-only default `id`.
    private static func identity(_ item: some Identifiable) -> AnyHashable {
        AnyHashable(item.id)
    }
}
