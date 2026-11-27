//
//  PersonalizationView.swift
//  BelloHub
//

import SwiftUI

/// More → Personalization. Reads the Services from the environment and hands them to `PersonalizationContentView`,
/// which owns the ViewModel.
struct PersonalizationView: View {
    @Environment(OptionCatalogService.self) private var options
    @Environment(ToastService.self) private var toasts

    var body: some View {
        PersonalizationContentView(options: options, toasts: toasts)
    }
}

#Preview {
    NavigationStack { PersonalizationView() }
        .environment(OptionCatalogService(vault: VaultService(repository: nil)))
        .environment(ToastService())
}
