//
//  ClientTagList.swift
//  BelloHub
//

import SwiftUI

/// The list "Tags" pushes from the client form (D108): her tags to tick, several at once until Done, and "New tag"
/// first, which asks for the name in the system alert; the tag it makes comes back ticked
/// (`ClientFormViewModel.addTag(named:)`). The alert sits on this screen, not on the form under it, so it shows over
/// the list she is looking at.
///
/// Every tag offers Edit and Delete, by swipe and long press (owner, 2026-11-28), through the Tags screen's own model:
/// Edit opens its sheet (`TagEditorSheet`), Delete asks with its words, "on N clients" included
/// (`tagDeletionDialog`), and takes the tag off every client (`ProfileService.deleteTag`). A deleted tag leaves the
/// form's choice (`onDeleted`), from here or from the sheet's own Delete.
struct ClientTagList: View {
    let tags: [Tag]
    let selection: Binding<Set<UUID>>
    /// `newClient.tag` or `clientEdit.tag`: rows `<idPrefix>.<index>`, `<idPrefix>.newButton`.
    let idPrefix: String
    let onCreate: (String) -> Void
    var onDeleted: (UUID) -> Void = { _ in }

    @State private var showsNewTag = false
    @State private var newTagName = ""
    /// The Tags screen's model, made when the list appears: its sheet, its counts and its delete.
    @State private var manager: TagsViewModel?
    @State private var editor: TagEditorMode?
    /// The tag the sheet opened on, so a Delete pressed inside the sheet reaches the form too.
    @State private var editedTag: Tag?
    @State private var pendingDeletion: Tag?
    @Environment(ProfileService.self) private var profile
    @Environment(VaultService.self) private var vault
    @Environment(ToastService.self) private var toasts: ToastService?

    var body: some View {
        ChoiceListView(
            title: LocalizedStringResource("clientForm.tags"),
            options: tags.map { ChoiceOption(id: $0.id, title: $0.name, isEditable: manager != nil) },
            selection: .multiple(selection),
            idPrefix: idPrefix,
            addTitle: "tags.new",
            onAdd: { showsNewTag = true },
            emptyIcon: .tag,
            emptyTitle: "tags.empty.title",
            emptyMessage: "tags.empty.message",
            onEdit: edit,
            onDelete: { id in pendingDeletion = tag(id) }
        )
        .alert(Text("onb.tags.newTitle"), isPresented: $showsNewTag) {
            TextField(text: $newTagName) { Text("onb.tags.namePrompt") }
                .accessibilityIdentifier("\(idPrefix).nameField")
            Button { commit() } label: { Text("onb.tags.add") }
                .accessibilityIdentifier("\(idPrefix).addButton")
            Button(role: .cancel) { newTagName = "" } label: { Text("common.cancel") }
        }
        .task {
            if manager == nil { manager = TagsViewModel(profile: profile, clients: vault.repository, toasts: toasts) }
            // The counts, for "N people will lose this tag".
            await manager?.loadAsync()
        }
        .belloSheet(item: $editor, onDismiss: editorClosed) { mode in
            if let manager { TagEditorSheet(mode: mode, viewModel: manager) }
        }
        .tagDeletionDialog(
            $pendingDeletion, anchor: .row, clientCount: { manager?.clientCount(for: $0) }, onConfirm: delete
        )
    }

    private func tag(_ id: UUID) -> Tag? {
        tags.first { $0.id == id }
    }

    private func commit() {
        onCreate(newTagName)
        newTagName = ""
    }

    private func edit(_ id: UUID) {
        guard let tag = tag(id) else { return }
        editedTag = tag
        editor = .edit(tag)
    }

    /// The sheet's own Delete closes it: the form drops the tag it no longer finds.
    private func editorClosed() {
        if let editedTag, !profile.tags.contains(where: { $0.id == editedTag.id }) { onDeleted(editedTag.id) }
        editedTag = nil
    }

    private func delete(_ tag: Tag) {
        Task {
            if await manager?.delete(tag) == true { onDeleted(tag.id) }
        }
    }
}
