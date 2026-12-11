//
//  HealthStartSheets.swift
//  BelloHub
//

import SwiftUI

/// Opens the consent or patch test sheet straight from another screen (WORK-15): the "No consent" and "No patch test"
/// lines before a visit lead to the form itself. Before D173 they opened the "Health and consents" folder, which then
/// opened the sheet; the folder is gone, so the sheet opens over the screen she is on. The sheets and their rules stay
/// with `ClientHealthViewModel`, made here for the time the sheet is open.
struct HealthStartSheets: ViewModifier {
    let clientID: UUID?
    @Binding var start: ClientHealthStart?
    let onClose: () -> Void

    @State private var health: ClientHealthViewModel?
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(\.photoProcessing) private var photoProcessing
    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content
            .onChange(of: start) { _, new in
                if let new { open(new) }
            }
            .belloSheet(item: patchSheet, onDismiss: close) { sheet in PatchTestSheet(viewModel: sheet) }
            .belloSheet(item: consentSheet, onDismiss: close) { sheet in ConsentRecordSheet(viewModel: sheet) }
    }

    private var patchSheet: Binding<PatchTestViewModel?> {
        Binding(get: { health?.patchSheet }, set: { health?.patchSheet = $0 })
    }

    private var consentSheet: Binding<ConsentRecordViewModel?> {
        Binding(get: { health?.consentSheet }, set: { health?.consentSheet = $0 })
    }

    /// Loads her papers first, so the consent sheet can offer her visits, then opens the sheet she asked for. When the
    /// vault cannot be read, a toast says so and nothing opens.
    private func open(_ wanted: ClientHealthStart) {
        guard let clientID, health == nil else { return }
        let model = ClientHealthViewModel(
            clientID: clientID, repository: vault.repository, records: vault.repository,
            formStore: vault.repository, profile: profile, photos: photoProcessing, locale: locale, toasts: toasts
        )
        health = model
        Task {
            await model.load()
            model.start(wanted)
            if model.patchSheet == nil, model.consentSheet == nil {
                if let message = model.errorMessage { toasts?.show(message, kind: .problem) }
                close()
            }
        }
    }

    private func close() {
        health = nil
        start = nil
        onClose()
    }
}

extension View {
    /// The consent or patch test sheet a pre-visit line asked for, over this screen (`HealthStartSheets`).
    func healthStartSheets(
        clientID: UUID?, start: Binding<ClientHealthStart?>, onClose: @escaping () -> Void
    ) -> some View {
        modifier(HealthStartSheets(clientID: clientID, start: start, onClose: onClose))
    }
}
