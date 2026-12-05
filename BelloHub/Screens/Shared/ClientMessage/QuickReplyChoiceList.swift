//
//  QuickReplyChoiceList.swift
//  BelloHub
//

import SwiftUI

/// The list "Quick reply" pushes from a message sheet (D108): "New reply" first, then her replies, each with the start
/// of its message under the name. One choice returns to the sheet. "New reply" opens the Quick replies editor over the
/// list; what she saves there is saved with her replies, so every message sheet lists it, and it comes back chosen
/// (`onClosedEditor` hands the replies there were before, `QuickReplyChoice.newReply` finds the new one).
///
/// Her own replies offer Edit and Delete, by swipe and long press (owner, 2026-11-28), through the Quick replies
/// screen's model: Edit opens the same editor on the reply, Delete asks with the same words
/// (`quickReplyDeletionDialog`) and the sheet's choice drops the reply (`onDeleted`). A built-in reply offers
/// neither: it is edited and put back on Quick replies, never deleted.
///
/// Identifiers: `<idPrefix>.list`, rows `<idPrefix>.<index>`, `<idPrefix>.newButton`, `<idPrefix>.<index>.editAction`,
/// `<idPrefix>.<index>.deleteAction` (`ChoiceListView`); the dialog's `quickReplyEditor.deleteConfirmButton`.
struct QuickReplyChoiceList: View {
    let replies: [QuickReply]
    let selection: Binding<UUID?>
    let idPrefix: String
    let onClosedEditor: (_ before: Set<UUID>) -> Void
    var onDeleted: (UUID) -> Void = { _ in }

    /// The editor's model, made when she taps "New reply" or Edit: the editor is the Quick replies screen's own sheet.
    @State private var editor: QuickRepliesViewModel?
    @State private var editorMode: QuickReplyEditorMode?
    @State private var before: Set<UUID> = []
    @State private var pendingDeletion: QuickReply?
    @Environment(BookingSetupService.self) private var setup
    @Environment(ProfileService.self) private var profile
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(\.locale) private var locale

    var body: some View {
        ChoiceListView(
            title: LocalizedStringResource("messageClient.replies"),
            options: replies.map { reply in
                ChoiceOption(
                    id: reply.id, title: reply.title,
                    subtitle: QuickReplyChoice.preview(QuickReplyWords.shown(reply.text, in: locale)),
                    // Built-in ones and the visit's own "Ask for the address" (D116) are not hers to edit or delete.
                    isEditable: reply.builtInKey == nil
                )
            },
            selection: .single(selection),
            idPrefix: idPrefix,
            addTitle: "quickReplies.new",
            onAdd: { open(.add) },
            emptyIcon: .chat,
            onEdit: { id in if let reply = reply(id) { open(.edit(reply)) } },
            onDelete: { id in pendingDeletion = reply(id) }
        )
        .belloSheet(item: $editorMode, onDismiss: closedEditor) { mode in
            if let editor { QuickReplyEditorSheet(mode: mode, viewModel: editor, locale: locale) }
        }
        .quickReplyDeletionDialog($pendingDeletion, anchor: .row, onConfirm: delete)
    }

    private func reply(_ id: UUID) -> QuickReply? {
        replies.first { $0.id == id }
    }

    private func closedEditor() {
        onClosedEditor(before)
    }

    private func makeEditor() -> QuickRepliesViewModel {
        if let editor { return editor }
        let made = QuickRepliesViewModel(service: setup, profile: profile.profile, toasts: toasts)
        editor = made
        return made
    }

    private func open(_ mode: QuickReplyEditorMode) {
        before = Set(setup.quickReplies.map(\.id))
        _ = makeEditor()
        editorMode = mode
    }

    private func delete(_ reply: QuickReply) {
        let manager = makeEditor()
        Task {
            if await manager.delete(reply) { onDeleted(reply.id) }
        }
    }
}
