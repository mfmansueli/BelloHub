//
//  SavedOptionEditing.swift
//  BelloHub
//

import SwiftUI

/// Rename and Delete of one of her saved words, with Personalization's words, wherever the word is offered:
/// Personalization itself, the client knowledge lists and the visit form's quick answers (owner, 2026-11-28: anything
/// she can create can be deleted, one rule per item). Rename is the system alert with the name to change; Delete asks
/// first and says that what she already wrote stays. Both go through `PersonalizationViewModel`, which says a duplicate
/// name or a failed write in the error alert here.
///
/// Identifiers: `personalization.renameField`, `personalization.renameSaveButton`,
/// `personalization.deleteConfirmButton`.
private struct SavedOptionEditing: ViewModifier {
    let viewModel: PersonalizationViewModel?
    @Binding var renaming: SavedOption?
    @Binding var deleting: SavedOption?
    /// The option as it was and its new name, once the catalog has it.
    let onRenamed: (SavedOption, String) -> Void
    /// The option the catalog no longer has.
    let onDeleted: (SavedOption) -> Void

    @State private var name = ""
    @State private var isSaving = false
    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content
            // Renaming a word she may have used is a change to something she has: the before → after sheet (D126).
            .belloSheet(item: $renaming) { option in renameSheet(option) }
            .onChange(of: renaming) { _, option in name = option?.name ?? "" }
            // Every list that offers a saved word shows it by its words: the question opens from that row. The one
            // removal confirmation (D126): the same "Delete" and Cancel as every other list.
            .removalDialog(
                removal,
                anchor: .removalRow(\SavedOption.name),
                title: { option, _ in
                    Text(spoken: LocalizedStringResource(
                        "personalization.delete.title", defaultValue: "Delete “\(option.name)”?"
                    ), locale: locale)
                },
                message: { _, _ in
                    Text(LocalizedStringResource(
                        "personalization.delete.message", defaultValue: "Records already written keep their words."
                    ))
                },
                identifier: "personalization.deleteConfirmButton",
                onConfirm: { option, _ in delete(option) }
            )
            .alert(Text("personalization.error.title"), isPresented: hasError) {
                Button(role: .cancel) {} label: { Text("common.close") }
            } message: {
                Text(verbatim: viewModel?.errorMessage ?? "")
            }
    }

    @ViewBuilder
    private func renameField(_ option: SavedOption) -> some View {
        BelloTextField(
            titleText: Text(option.context.title.localized(in: locale)), text: $name,
            identifier: "personalization.renameField"
        )
        // A failed rename keeps the sheet and says why here; the alert behind it waits for no one.
        if let message = viewModel?.errorMessage {
            ErrorNotice(message: message).accessibilityIdentifier("personalization.renameError")
        }
    }

    private func renameSheet(_ option: SavedOption) -> some View {
        ChangeConfirmSheet(
            title: "personalization.rename", intro: Text("personalization.rename.message"),
            before: option.name, after: name,
            confirmTitle: Text("personalization.rename.save"),
            confirmIdentifier: "personalization.renameSaveButton", isSaving: isSaving,
            canConfirm: !isSaving, onConfirm: rename, onClose: { renaming = nil },
            content: { renameField(option) }
        )
        .presentationDetents([.medium, .large])
    }

    /// `deleting` as the removal it asks about.
    private var removal: Binding<RemovalRequest<SavedOption>?> {
        Binding(get: { deleting.map(RemovalRequest.delete) }, set: { deleting = $0?.item })
    }

    private var hasError: Binding<Bool> {
        Binding(
            get: { renaming == nil && viewModel?.errorMessage != nil },
            set: { if !$0 { viewModel?.errorMessage = nil } }
        )
    }

    private func rename() {
        guard let option = renaming, let viewModel, !isSaving else { return }
        let typed = name
        viewModel.errorMessage = nil
        isSaving = true
        Task {
            defer { isSaving = false }
            guard await viewModel.renameAsync(option.id, to: typed) else { return }
            renaming = nil
            onRenamed(option, viewModel.option(id: option.id)?.name ?? typed)
        }
    }

    private func delete(_ option: SavedOption) {
        guard let viewModel else { return }
        Task {
            if await viewModel.deleteAsync(option.id) { onDeleted(option) }
        }
    }
}

extension View {
    /// Rename (set `renaming`) and Delete (set `deleting`, asked first) of one of her saved words. Without a model
    /// (no catalog reachable) nothing is offered, so nothing is shown.
    func savedOptionEditing(
        _ viewModel: PersonalizationViewModel?, renaming: Binding<SavedOption?>, deleting: Binding<SavedOption?>,
        onRenamed: @escaping (SavedOption, String) -> Void = { _, _ in },
        onDeleted: @escaping (SavedOption) -> Void = { _ in }
    ) -> some View {
        modifier(SavedOptionEditing(
            viewModel: viewModel, renaming: renaming, deleting: deleting, onRenamed: onRenamed, onDeleted: onDeleted
        ))
    }
}
