//
//  RemovalDialog.swift
//  BelloHub
//

import SwiftUI

/// The one confirmation before archiving or deleting something she made (D126): the system's confirmation, opened
/// from what asked (`anchoredConfirmation`: the sheet's button, or the row a swipe or a menu acted on), with the same
/// words everywhere: "Archive" or "Delete" as the destructive button, and Cancel. The caller writes the title and the
/// one message line (they name the item and say what stays), so the words of the button are never a feature's own.
///
/// Identifiers: `removalDialog.archive`, `removalDialog.delete`, `removalDialog.cancel`.
private struct RemovalDialog<Item: Identifiable>: ViewModifier {
    @Binding var request: RemovalRequest<Item>?
    let anchor: ConfirmationAnchor
    let title: (Item, RemovalRequest<Item>.Kind) -> Text
    let message: (Item, RemovalRequest<Item>.Kind) -> Text?
    /// The destructive button's identifier when a screen's UI tests already know it; nil gives `removalDialog.<kind>`.
    let identifier: String?
    let onConfirm: (Item, RemovalRequest<Item>.Kind) -> Void

    func body(content: Content) -> some View {
        content.anchoredConfirmation(
            request.map { title($0.item, $0.kind) } ?? Text(verbatim: ""), item: $request, anchor: anchor
        ) { request in
            Button(role: .destructive) { onConfirm(request.item, request.kind) } label: {
                Text(request.kind == .archive ? "removal.archive" : "removal.delete")
            }
            .accessibilityIdentifier(
                identifier ?? (request.kind == .archive ? "removalDialog.archive" : "removalDialog.delete")
            )
            Button(role: .cancel) {} label: { Text("common.cancel") }
                .accessibilityIdentifier("removalDialog.cancel")
        } message: { request in
            if let line = message(request.item, request.kind) { line }
        }
    }
}

extension View {
    /// Asks before archiving or deleting `request`'s item (set it to present the question); calls `onConfirm` when
    /// she agrees. Attach it to the button that sets `request`, or, when a list's swipe or menu sets it, above the list
    /// with `anchor: .row(...)` and each row marked `confirmationRow(_:)` with the same key.
    func removalDialog<Item: Identifiable>(
        _ request: Binding<RemovalRequest<Item>?>,
        anchor: ConfirmationAnchor = .control,
        title: @escaping (Item, RemovalRequest<Item>.Kind) -> Text,
        message: @escaping (Item, RemovalRequest<Item>.Kind) -> Text? = { _, _ in nil },
        identifier: String? = nil,
        onConfirm: @escaping (Item, RemovalRequest<Item>.Kind) -> Void
    ) -> some View {
        modifier(RemovalDialog(
            request: request, anchor: anchor, title: title, message: message, identifier: identifier,
            onConfirm: onConfirm
        ))
    }
}
