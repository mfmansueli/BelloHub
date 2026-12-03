//
//  FormNewFieldSheet.swift
//  BelloHub
//

import SwiftUI

/// The client-field editor opened from an answer, its place fixed on the client. Comes back with the key of the field
/// she made, or with nothing when she cancelled.
struct FormNewFieldSheet: View {
    let onCreated: (String) -> Void

    @State private var model: RecordTemplateViewModel?
    @State private var keysBefore: Set<String> = []
    @Environment(ProfileService.self) private var profile
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(ToastService.self) private var toasts: ToastService?

    var body: some View {
        Group {
            if let model {
                FieldEditorSheet(mode: .add, viewModel: model, place: .client)
            } else {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .onAppear(perform: start)
        .onDisappear {
            if let key = keys.subtracting(keysBefore).first { onCreated(key) }
        }
    }

    /// Her client fields, for the professions she has.
    private var keys: Set<String> {
        let professions = profile.profile?.professions ?? []
        return Set(professions.flatMap { profile.template?.clientFields(for: $0) ?? [] }.map(\.key))
    }

    private func start() {
        guard model == nil else { return }
        keysBefore = keys
        let localization = InterfaceLocale.localization
        let catalog = (try? ProfessionCatalog.loadBundled(localization: localization))
            ?? ProfessionCatalog(localization: localization.rawValue, status: "needs_review", entries: [])
        model = RecordTemplateViewModel(
            profile: profile, catalog: catalog, services: vault?.repository, toasts: toasts
        )
    }
}
