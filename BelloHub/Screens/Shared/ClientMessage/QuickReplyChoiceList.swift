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
/// Identifiers: `<idPrefix>.list`, rows `<idPrefix>.<index>`, `<idPrefix>.newButton` (`ChoiceListView`).
struct QuickReplyChoiceList: View {
    let replies: [QuickReply]
    let selection: Binding<UUID?>
    let idPrefix: String
    let onClosedEditor: (_ before: Set<UUID>) -> Void

    /// The editor's model, made when she taps "New reply": the editor is the Quick replies screen's own sheet.
    @State private var editor: QuickRepliesViewModel?
    @State private var showsEditor = false
    @State private var before: Set<UUID> = []
    @Environment(BookingSetupService.self) private var setup
    @Environment(ProfileService.self) private var profile
    @Environment(ToastService.self) private var toasts: ToastService?

    var body: some View {
        ChoiceListView(
            title: LocalizedStringResource("messageClient.replies"),
            options: replies.map { reply in
                ChoiceOption(id: reply.id, title: reply.title, subtitle: QuickReplyChoice.preview(reply.text))
            },
            selection: .single(selection),
            idPrefix: idPrefix,
            addTitle: "quickReplies.new",
            onAdd: openEditor,
            emptyIcon: .chat
        )
        .sheet(isPresented: $showsEditor, onDismiss: closedEditor) {
            if let editor { QuickReplyEditorSheet(mode: .add, viewModel: editor) }
        }
    }

    private func closedEditor() {
        onClosedEditor(before)
    }

    private func openEditor() {
        before = Set(setup.quickReplies.map(\.id))
        editor = QuickRepliesViewModel(service: setup, profile: profile.profile, toasts: toasts)
        showsEditor = true
    }
}
