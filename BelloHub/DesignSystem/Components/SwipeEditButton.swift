//
//  SwipeEditButton.swift
//  BelloHub
//

import SwiftUI

/// The Edit of a row's trailing swipe and its twin in the row's long-press menu (D363): it opens the editor the row's
/// tap opens, in `SwipePalette.neutral`. On the swipe it stands inside Delete, so Delete keeps the edge.
struct SwipeEditButton: View {
    var title = Text("choice.action.edit")
    var identifier: String?
    let action: () -> Void

    var body: some View {
        if let identifier {
            button.accessibilityIdentifier(identifier)
        } else {
            button
        }
    }

    private var button: some View {
        Button(action: action) {
            Label { title } icon: { Image(icon: .pencil) }
        }
        .tint(SwipePalette.neutral)
    }
}

#Preview {
    List {
        Text(verbatim: "Glow Facial")
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                SwipeDeleteButton(title: Text(verbatim: "Delete"), icon: .trash) {}
                SwipeEditButton {}
            }
    }
}
