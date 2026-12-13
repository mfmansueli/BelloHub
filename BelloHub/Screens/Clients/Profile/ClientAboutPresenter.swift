//
//  ClientAboutPresenter.swift
//  BelloHub
//

import SwiftUI

/// The sheets of About over the client's record: what is still empty (Add), fill a field in, make one, open one she
/// switched off, the note's lines, and each list in its own sheet (CV-SO3). Each comes back to the same place, with
/// the row it changed marked.
struct ClientAboutPresenter: ViewModifier {
    @Binding var sheets: ClientAboutSheets
    let viewModel: ClientProfileViewModel
    let vault: VaultService
    let toasts: ToastService?
    let formatters: Formatters
    let actions: AboutClientActions
    @Environment(ClientRegistrationService.self) private var registration
    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content
            .modifier(AddChoicesPresenter(
                isPresented: $sheets.showsAdd, title: "clientRecord.about.add.title",
                identifier: "clientRecord.about.add", choices: choices, note: "clientRecord.about.add.note"
            ))
            .belloSheet(item: $sheets.filling) { row in
                ClientFieldFillSheet(row: row) { entry in
                    let saved = await viewModel.saveField(entry, toasts: toasts)
                    if saved { viewModel.highlightedField = entry.key }
                    return saved
                }
            }
            .belloSheet(item: $sheets.editingList) { section in
                AboutListSheet(
                    section: section, clientID: viewModel.clientID, vault: vault, registrar: registration,
                    toasts: toasts, onSaved: viewModel.refresh
                )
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

    /// Everything still empty, and a field of her own.
    private func choices() -> [AddChoice] {
        let missing = AboutClientRow.missing(viewModel.aboutRows(formatters: formatters, locale: locale))
        return missing.map { row in
            AddChoice(id: "clientRecord.about.add.\(row.id)", title: Text(verbatim: row.label)) {
                actions.perform(row.target)
            }
        } + [
            AddChoice(id: "clientRecord.remember.newField", title: Text("clientRecord.remember.newField")) {
                sheets.newField = NewRecordFieldRequest(place: .client)
            }
        ]
    }
}
