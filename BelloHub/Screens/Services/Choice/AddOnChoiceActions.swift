//
//  AddOnChoiceActions.swift
//  BelloHub
//

import SwiftUI

/// Edit and Delete of one of her add-ons on a pushed add-on list (PICK-2: what she can create with "New add-on" she
/// can delete there too). Edit opens the Add-ons editor on it (`AddOnEditorSheet`, mode `.edit`); Delete asks with
/// the Add-ons screen's own dialog (`addOnDeletionDialog`) and deletes through the same `AddOnsViewModel.delete`.
/// `onChange` runs when the editor closes and when an add-on is gone (deleted here, from its editor, or by Try
/// again on the toast), so the caller reads its list again and drops a choice that is gone.
///
/// Identifiers: the dialog's `<idPrefix>.deleteConfirmButton`; the editor's own (`addOnEditor.*`).
private struct AddOnChoiceActions: ViewModifier {
    @Binding var request: CatalogChoiceRequest?
    let idPrefix: String
    let onChange: () -> Void

    @State private var model: AddOnsViewModel?
    @State private var editor: AddOnEditorMode?
    @State private var pendingDeletion: AddOn?
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(\.locale) private var locale

    /// Prices and minutes in her business region, as on the Services screens.
    private var formatters: Formatters { CalendarSettings(profile: profile.profile).formatters(locale: locale) }

    func body(content: Content) -> some View {
        content
            .onChange(of: request) { _, asked in
                guard let asked else { return }
                request = nil
                Task { await open(asked) }
            }
            .onChange(of: model?.addOns.map(\.id) ?? []) { before, after in
                if !Set(before).subtracting(after).isEmpty { onChange() }
            }
            .belloSheet(item: $editor, onDismiss: onChange) { mode in
                if let model { AddOnEditorSheet(mode: mode, viewModel: model, formatters: formatters) }
            }
            .addOnDeletionDialog(
                $pendingDeletion, anchor: .row, identifier: "\(idPrefix).deleteConfirmButton",
                onConfirm: { addOn in Task { await model?.delete(addOn) } }
            )
    }

    /// Reads her add-ons again, then opens what she asked for.
    private func open(_ asked: CatalogChoiceRequest) async {
        let loaded = model ?? AddOnsViewModel(repository: vault.repository, locale: locale, toasts: toasts)
        model = loaded
        await loaded.loadAsync()
        guard let addOn = loaded.addOns.first(where: { $0.id == asked.id }) else { return }
        switch asked {
        case .edit: editor = .edit(addOn)
        case .delete: pendingDeletion = addOn
        }
    }
}

extension View {
    /// Answers `request` from a pushed add-on list: the editor for `.edit`, the delete dialog for `.delete`.
    /// `onChange` runs after an edit or once an add-on is gone, so the caller reads its list again.
    func addOnChoiceActions(
        _ request: Binding<CatalogChoiceRequest?>, idPrefix: String, onChange: @escaping () -> Void
    ) -> some View {
        modifier(AddOnChoiceActions(request: request, idPrefix: idPrefix, onChange: onChange))
    }
}
