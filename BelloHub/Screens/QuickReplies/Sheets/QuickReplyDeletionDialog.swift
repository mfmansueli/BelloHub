//
//  QuickReplyDeletionDialog.swift
//  BelloHub
//

import SwiftUI

/// The confirmation before one of her own quick replies is deleted, shared by the reply's sheet, the swipe on Quick
/// replies and the list a message sheet pushes (owner, 2026-11-28: one rule per item). A built-in reply is never
/// offered for deletion; it can only go back to the original.
private struct QuickReplyDeletionDialog: ViewModifier {
    @Binding var reply: QuickReply?
    let anchor: ConfirmationAnchor
    let onConfirm: (QuickReply) -> Void

    func body(content: Content) -> some View {
        content.deletionDialog(
            $reply,
            anchor: anchor,
            title: { _ in Text("quickReplies.editor.deleteTitle") },
            message: { _ in Text("quickReplies.editor.deleteMessage") },
            confirm: DeletionConfirm(
                title: "quickReplies.editor.delete", identifier: "quickReplyEditor.deleteConfirmButton"
            ),
            onConfirm: onConfirm
        )
    }
}

extension View {
    /// Asks before deleting `reply` (set it to a reply to present the dialog); calls `onConfirm` when she agrees.
    /// `anchor`: as `deletionDialog`'s.
    func quickReplyDeletionDialog(
        _ reply: Binding<QuickReply?>, anchor: ConfirmationAnchor = .control, onConfirm: @escaping (QuickReply) -> Void
    ) -> some View {
        modifier(QuickReplyDeletionDialog(reply: reply, anchor: anchor, onConfirm: onConfirm))
    }
}
