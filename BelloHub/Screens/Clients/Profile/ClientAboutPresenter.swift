//
//  ClientAboutPresenter.swift
//  BelloHub
//

import SwiftUI

/// The sheets of About over the client's record: fill a field in, make one, open one she switched off, the note's
/// lines. Each comes back to the same place, with the row it changed marked.
struct ClientAboutPresenter: ViewModifier {
    @Binding var sheets: ClientAboutSheets
    let viewModel: ClientProfileViewModel
    let vault: VaultService
    let toasts: ToastService?
    let formatters: Formatters

    func body(content: Content) -> some View {
        content
            .belloSheet(item: $sheets.filling) { row in
                ClientFieldFillSheet(row: row) { entry in
                    let saved = await viewModel.saveField(entry, toasts: toasts)
                    if saved { viewModel.highlightedField = entry.key }
                    return saved
                }
            }
            .newRecordField($sheets.newField) { field in viewModel.highlightedField = field.key }
            .recordFieldEditor($sheets.editingField)
            .belloSheet(isPresented: $sheets.showsNote) {
                ClientNoteSheet(
                    viewModel: ClientNoteViewModel(
                        clientID: viewModel.clientID, repository: vault.repository, toasts: toasts
                    ),
                    firstName: viewModel.snapshot?.client.firstName ?? "", formatters: formatters,
                    onSaved: viewModel.refresh
                )
            }
    }
}
