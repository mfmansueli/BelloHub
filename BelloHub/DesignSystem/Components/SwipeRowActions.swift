//
//  SwipeRowActions.swift
//  BelloHub
//

import SwiftUI

/// What one row of hers offers, by D363's rule: Edit (when the row opens an editor) and Delete (only on what she
/// created, asked first) on the trailing swipe, Switch off / Switch on on the leading one, and all of them in the long
/// press. A row with none has no swipe. `swipeRowActions(_:)` puts them on a list row; `SwipeRowActionButtons` draws
/// one place, for a long-press menu that already has other items (`reorderActions`).
struct SwipeRowActions {
    /// Opens the row's editor.
    struct Edit {
        var identifier: String?
        let perform: () -> Void
    }

    /// Deletes what she created; the screen asks first (`SwipeDeleteButton`).
    struct Delete {
        let title: Text
        var icon: Icon?
        /// The swipe's and the menu's (they never show together).
        var identifier: String?
        let perform: () -> Void
    }

    /// Switches the item off or on (`ItemStateSwipeButton`).
    struct ItemState {
        let isOn: Bool
        let identifier: String
        let onSetOn: (Bool) -> Void
    }

    var edit: Edit?
    var delete: Delete?
    var state: ItemState?

    var hasTrailing: Bool { edit != nil || delete != nil }
    var isEmpty: Bool { !hasTrailing && state == nil }
}
