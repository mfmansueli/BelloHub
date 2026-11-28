//
//  SwipeDeleteButton.swift
//  BelloHub
//

import SwiftUI

/// The Delete of a row's trailing swipe, and its twin in the row's long-press menu, when a question follows: the
/// action only says what to delete, and the screen's deletion dialog asks. Red by `SwipePalette.destructive` (the tab
/// tint drew it white on near-white in dark mode).
///
/// On the swipe it has no destructive role. With the role the system list takes the row out the moment it is tapped,
/// before her answer: a Cancel left a row the data still had missing from the list (Services, Tags, record fields,
/// the visit form's products; `DeleteSwipeCancelUITests`, `CreateAndDeleteUITests`), and the list's next update
/// stopped the app (UICollectionView "invalid number of items", 2026-11-28). In the long-press menu the role only
/// colors the item, so there it keeps it. `scripts/check-ui-patterns.py` fails a swipe that asks with the role.
struct SwipeDeleteButton: View {
    /// Where the button is drawn.
    enum Place {
        case swipe, menu
    }

    let title: Text
    var icon: Icon?
    var place: Place = .swipe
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
        Button(role: place == .menu ? .destructive : nil, action: action) {
            if let icon {
                Label { title } icon: { Image(icon: icon) }
            } else {
                title
            }
        }
        .tint(SwipePalette.destructive)
    }
}

#Preview {
    List {
        Text(verbatim: "Glow Facial")
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                SwipeDeleteButton(title: Text(verbatim: "Delete"), icon: .trash) {}
            }
            .contextMenu {
                SwipeDeleteButton(title: Text(verbatim: "Delete"), icon: .trash, place: .menu) {}
            }
    }
}
