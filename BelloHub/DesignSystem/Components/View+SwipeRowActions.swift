//
//  View+SwipeRowActions.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// D363 on a list row: Switch off / on on the leading swipe, Edit then Delete on the trailing one, and all of them
    /// in the long-press menu. A side with nothing has no swipe.
    func swipeRowActions(_ actions: SwipeRowActions) -> some View {
        swipeRowSwipes(actions)
            .contextMenu {
                if !actions.isEmpty { SwipeRowActionButtons(actions: actions, place: .menu) }
            }
    }

    /// The two swipes alone, for a row whose long-press menu is drawn elsewhere: `reorderActions` lists the moves,
    /// then `SwipeRowActionButtons(place: .menu)` (a second menu on the row would hide the first).
    func swipeRowSwipes(_ actions: SwipeRowActions) -> some View {
        swipeActions(edge: .leading) {
            if actions.state != nil { SwipeRowActionButtons(actions: actions, place: .leading) }
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            if actions.hasTrailing { SwipeRowActionButtons(actions: actions, place: .trailing) }
        }
    }
}
