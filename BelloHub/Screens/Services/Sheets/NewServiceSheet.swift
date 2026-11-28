//
//  NewServiceSheet.swift
//  BelloHub
//

import SwiftUI

/// "New service" on any pushed service list (D110): the Services editor, opened in place over the form she is filling.
/// What it saves is handed back, so the caller chooses it and she never has to look for it.
struct NewServiceSheet: View {
    let onCreated: (Service) -> Void

    @State private var model: ServicesViewModel?
    @State private var known: Set<UUID> = []
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(\.locale) private var locale

    /// Prices and minutes in her business region, as on the Services screens.
    private var formatters: Formatters { CalendarSettings(profile: profile.profile).formatters(locale: locale) }

    var body: some View {
        Group {
            if let model {
                ServiceEditorSheet(mode: .add, viewModel: model, formatters: formatters)
            } else {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity).background(Palette.bg)
            }
        }
        // Loaded first, so a new service gets the category most of hers use and a place at the end of the list.
        .task {
            guard model == nil else { return }
            let loading = ServicesViewModel(repository: vault.repository, locale: locale, toasts: toasts)
            await loading.loadAsync()
            known = Set(loading.services.map(\.id))
            model = loading
        }
        .onDisappear {
            if let created = model?.services.first(where: { !known.contains($0.id) }) { onCreated(created) }
        }
    }
}
