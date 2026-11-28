//
//  DeletionDialog.swift
//  BelloHub
//

import SwiftUI

/// The confirmation before something she made is deleted, shared by the swipe on a list and the delete button of
/// its sheet. The caller writes the title and the message (they name the item and say what stays), so the dialog has
/// no wording of its own; it only makes sure nothing is deleted without a second tap. It opens from what asked
/// (`anchoredConfirmation`): the sheet's Delete button, or, for a swipe or a long-press menu item, the row itself.
private struct DeletionDialog<Item: Identifiable>: ViewModifier {
    @Binding var item: Item?
    let anchor: ConfirmationAnchor
    let title: (Item) -> Text
    let message: (Item) -> Text
    let confirm: DeletionConfirm
    let onConfirm: (Item) -> Void

    func body(content: Content) -> some View {
        content.anchoredConfirmation(item.map(title) ?? Text(verbatim: ""), item: $item, anchor: anchor) { item in
            Button(role: .destructive) { onConfirm(item) } label: { Text(confirm.title) }
                .accessibilityIdentifier(confirm.identifier)
            Button(role: .cancel) {} label: { Text("common.cancel") }
                .accessibilityIdentifier("deletionDialog.cancelButton")
        } message: { item in
            message(item)
        }
    }
}

extension View {
    /// Asks before deleting `item` (set it to an item to present the dialog); calls `onConfirm` when she agrees.
    /// Attach it to the Delete button that sets `item`, or, when a list's swipe or menu sets it, above the list with
    /// `anchor: .row` and each row marked `confirmationRow(_:)`, so the question points at the row being deleted.
    func deletionDialog<Item: Identifiable>(
        _ item: Binding<Item?>,
        anchor: ConfirmationAnchor = .control,
        title: @escaping (Item) -> Text,
        message: @escaping (Item) -> Text,
        confirm: DeletionConfirm,
        onConfirm: @escaping (Item) -> Void
    ) -> some View {
        modifier(DeletionDialog(
            item: item, anchor: anchor, title: title, message: message, confirm: confirm, onConfirm: onConfirm
        ))
    }
}
