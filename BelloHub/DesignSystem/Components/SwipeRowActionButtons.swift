//
//  SwipeRowActionButtons.swift
//  BelloHub
//

import SwiftUI

/// The buttons of one row's `SwipeRowActions` for one place (D363). On the trailing swipe the first button is the
/// outermost, so Delete comes first and keeps the edge, Edit inside it; in the menu Edit leads and Delete ends it,
/// where the destructive item goes.
struct SwipeRowActionButtons: View {
    enum Place {
        case leading, trailing, menu
    }

    let actions: SwipeRowActions
    let place: Place

    var body: some View {
        switch place {
        case .leading:
            stateButton
        case .trailing:
            deleteButton(.swipe)
            editButton
        case .menu:
            editButton
            stateButton
            deleteButton(.menu)
        }
    }

    @ViewBuilder
    private var editButton: some View {
        if let edit = actions.edit {
            SwipeEditButton(identifier: edit.identifier, action: edit.perform)
        }
    }

    @ViewBuilder
    private var stateButton: some View {
        if let state = actions.state {
            ItemStateSwipeButton(isOn: state.isOn, identifier: state.identifier, onSetOn: state.onSetOn)
        }
    }

    @ViewBuilder
    private func deleteButton(_ swipePlace: SwipeDeleteButton.Place) -> some View {
        if let delete = actions.delete {
            SwipeDeleteButton(
                title: delete.title, icon: delete.icon, place: swipePlace,
                identifier: swipePlace == .swipe ? delete.identifier : nil, action: delete.perform
            )
        }
    }
}
