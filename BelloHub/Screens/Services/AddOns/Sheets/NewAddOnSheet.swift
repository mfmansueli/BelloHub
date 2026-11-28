//
//  NewAddOnSheet.swift
//  BelloHub
//

import SwiftUI

/// "New add-on" on any pushed add-on list (D110): the Add-ons editor, opened in place; what it saves is handed back so
/// the caller adds it to the visit.
struct NewAddOnSheet: View {
    let onCreated: (AddOn) -> Void

    @State private var model: AddOnsViewModel?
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
                AddOnEditorSheet(mode: .add, viewModel: model, formatters: formatters)
            } else {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity).background(Palette.bg)
            }
        }
        .task {
            guard model == nil else { return }
            let loading = AddOnsViewModel(repository: vault.repository, locale: locale, toasts: toasts)
            await loading.loadAsync()
            known = Set(loading.addOns.map(\.id))
            model = loading
        }
        .onDisappear {
            if let created = model?.addOns.first(where: { !known.contains($0.id) }) { onCreated(created) }
        }
    }
}
