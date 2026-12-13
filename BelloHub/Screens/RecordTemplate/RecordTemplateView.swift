//
//  RecordTemplateView.swift
//  BelloHub
//

import SwiftUI

/// 6.13 Record fields, as More and AI settings open it. It reads the toast service from the environment and hands
/// it, with the Services its caller passes, to `RecordTemplateContentView`, which owns the ViewModel: a View cannot
/// read the environment in its `init`.
struct RecordTemplateView: View {
    let profile: ProfileService
    let services: (any AgendaRepository)?
    /// The moment it opens on: About the client, or After the visit (Products' old doors open there).
    let tab: RecordTemplateTab

    @Environment(ToastService.self) private var toasts
    @Environment(OptionCatalogService.self) private var options: OptionCatalogService?
    @Environment(VaultService.self) private var vault: VaultService?

    init(profile: ProfileService, services: (any AgendaRepository)? = nil, tab: RecordTemplateTab = .client) {
        self.profile = profile
        self.services = services
        self.tab = tab
    }

    var body: some View {
        RecordTemplateContentView(
            profile: profile, services: services, toasts: toasts, options: options, repository: vault?.repository,
            tab: tab
        )
    }
}

#Preview {
    NavigationStack {
        RecordTemplateView(profile: ProfileService(vault: VaultService(repository: nil)))
    }
    .environment(ToastService())
}
