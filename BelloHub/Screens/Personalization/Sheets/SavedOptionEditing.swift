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
    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content
            .alert(Text("personalization.rename"), isPresented: isRenaming) {
                TextField(text: $name) { Text("personalization.rename") }
                    .accessibilityIdentifier("personalization.renameField")
                Button(role: .cancel) {} label: { Text("common.cancel") }
                Button { rename() } label: { Text("personalization.rename.save") }
                    .accessibilityIdentifier("personalization.renameSaveButton")
            } message: {
                Text("personalization.rename.message")
            }
            .onChange(of: renaming) { _, option in name = option?.name ?? "" }
            // Every list that offers a saved word shows it by its words: the question opens from that row.
            .deletionDialog(
                $deleting,
                anchor: .row(\SavedOption.name),
                title: { option in
                    Text(spoken: LocalizedStringResource(
                        "personalization.delete.title", defaultValue: "Delete “\(option.name)”?"
                    ), locale: locale)
                },
                message: { _ in
                    Text(LocalizedStringResource(
                        "personalization.delete.message", defaultValue: "Records already written keep their words."
                    ))
                },
                confirm: DeletionConfirm(
                    title: "personalization.delete", identifier: "personalization.deleteConfirmButton"
                ),
                onConfirm: delete
            )
            .alert(Text("personalization.error.title"), isPresented: hasError) {
                Button(role: .cancel) {} label: { Text("common.close") }
            } message: {
                Text(verbatim: viewModel?.errorMessage ?? "")
            }
    }

    private var isRenaming: Binding<Bool> {
        Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })
    }

    private var hasError: Binding<Bool> {
        Binding(get: { viewModel?.errorMessage != nil }, set: { if !$0 { viewModel?.errorMessage = nil } })
    }

    private func rename() {
        guard let option = renaming, let viewModel else { return }
        let typed = name
        Task {
            guard await viewModel.renameAsync(option.id, to: typed) else { return }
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
