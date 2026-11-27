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

    @Environment(ToastService.self) private var toasts

    init(profile: ProfileService, services: (any AgendaRepository)? = nil) {
        self.profile = profile
        self.services = services
    }

    var body: some View {
        RecordTemplateContentView(profile: profile, services: services, toasts: toasts)
    }
}

#Preview {
    NavigationStack {
        RecordTemplateView(profile: ProfileService(vault: VaultService(repository: nil)))
    }
    .environment(ToastService())
}
