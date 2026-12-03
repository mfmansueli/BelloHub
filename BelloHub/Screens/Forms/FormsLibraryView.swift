//
//  FormsLibraryView.swift
//  BelloHub
//

import SwiftUI

/// Mais › Forms (FORMS-A). The entry More pushes: it reads the Services from the environment and hands them to
/// FormsLibraryContentView, which owns the ViewModel (the same split as FormTemplatesView).
struct FormsLibraryView: View {
    @Environment(FormsService.self) private var forms
    @Environment(ProfileService.self) private var profile
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(FormResponseService.self) private var responses: FormResponseService?
    @Environment(\.locale) private var locale

    var body: some View {
        FormsLibraryContentView(viewModel: FormsLibraryViewModel(
            forms: forms, professions: { [profile] in profile.profile?.professions ?? [] },
            localization: AppLocalization(locale: locale), health: vault?.repository,
            responses: responses
        ))
    }
}

#if DEBUG
#Preview {
    let vault = VaultService(repository: InMemoryClientRecordRepository())
    return NavigationStack { FormsLibraryView() }
        .environment(vault)
        .environment(ProfileService(vault: vault))
        .environment(FormsService(repository: InMemoryClientRecordRepository()))
}
#endif
