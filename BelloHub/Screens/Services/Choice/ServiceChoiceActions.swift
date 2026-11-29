//
//  ServiceChoiceActions.swift
//  BelloHub
//

import SwiftUI

/// Edit and Delete of one of her services on a pushed service list (PICK-2: what she can create with "New service"
/// she can delete there too). Edit opens the Services editor on it (`ServiceEditorSheet`, mode `.edit`); Delete asks
/// with the Services screen's own dialog (`serviceDeletionDialog`) and deletes through the same
/// `ServicesViewModel.delete`. The ViewModel is read from the vault when she asks, so the dialog counts her booked
/// visits as they are now. `onChange` runs when the editor closes and when a service is gone (deleted here, from its
/// editor, or by Try again on the toast), so the caller reads its list again and drops a choice that is gone.
///
/// Identifiers: the dialog's `<idPrefix>.deleteConfirmButton`; the editor's own (`serviceEditor.*`).
private struct ServiceChoiceActions: ViewModifier {
    @Binding var request: CatalogChoiceRequest?
    let idPrefix: String
    let onChange: () -> Void

    @State private var model: ServicesViewModel?
    @State private var editor: ServiceEditorMode?
    @State private var pendingDeletion: Service?
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(BookingSyncService.self) private var inbox: BookingSyncService?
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
            .onChange(of: model?.services.map(\.id) ?? []) { before, after in
                if !Set(before).subtracting(after).isEmpty { onChange() }
            }
            .belloSheet(item: $editor, onDismiss: onChange) { mode in
                if let model { ServiceEditorSheet(mode: mode, viewModel: model, formatters: formatters) }
            }
            .serviceDeletionDialog(
                $pendingDeletion, anchor: .row, viewModel: model, identifier: "\(idPrefix).deleteConfirmButton",
                onConfirm: { service in Task { await model?.delete(service) } }
            )
    }

    /// Reads her services (and the counts the dialog says) again, then opens what she asked for.
    private func open(_ asked: CatalogChoiceRequest) async {
        let loaded = model ?? ServicesViewModel(
            repository: vault.repository, locale: locale,
            waitlist: { [inbox] in inbox?.snapshot.waitlist ?? [] }, toasts: toasts
        )
        model = loaded
        await loaded.loadAsync()
        guard let service = loaded.services.first(where: { $0.id == asked.id }) else { return }
        switch asked {
        case .edit: editor = .edit(service)
        case .delete: pendingDeletion = service
        }
    }
}

extension View {
    /// Answers `request` from a pushed service list: the editor for `.edit`, the delete dialog for `.delete`.
    /// `onChange` runs after an edit or once a service is gone, so the caller reads its list again.
    func serviceChoiceActions(
        _ request: Binding<CatalogChoiceRequest?>, idPrefix: String, onChange: @escaping () -> Void
    ) -> some View {
        modifier(ServiceChoiceActions(request: request, idPrefix: idPrefix, onChange: onChange))
    }
}
