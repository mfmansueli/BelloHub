//
//  HealthFormDetailView.swift
//  BelloHub
//

import SwiftUI

/// The health form's detail (A19-detalhe), pushed from its row in the library. It only reads the Services from the
/// environment and hands them to `HealthFormDetailContentView`, which owns the ViewModel.
struct HealthFormDetailView: View {
    @Environment(FormsService.self) private var forms
    @Environment(ProfileService.self) private var profile
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(FormLinkService.self) private var links: FormLinkService?
    @Environment(\.locale) private var locale

    var body: some View {
        HealthFormDetailContentView(viewModel: HealthFormDetailViewModel(
            forms: forms, health: vault?.repository, links: links,
            professions: { [profile] in profile.profile?.professions ?? [] },
            localization: AppLocalization(locale: locale)
        ))
    }
}

#if DEBUG
#Preview {
    let vault = VaultService(repository: InMemoryClientRecordRepository())
    return NavigationStack { HealthFormDetailView() }
        .environment(vault)
        .environment(ProfileService(vault: vault))
        .environment(FormsService(repository: InMemoryClientRecordRepository()))
}
#endif
