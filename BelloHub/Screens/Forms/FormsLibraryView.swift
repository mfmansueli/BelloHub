//
//  FormsLibraryView.swift
//  BelloHub
//

import SwiftUI

struct FormsLibraryView: View {
    @Environment(FormsService.self) private var forms
    @Environment(ProfileService.self) private var profile
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(FormResponseService.self) private var responses: FormResponseService?
    @Environment(FormLinkService.self) private var links: FormLinkService?
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @Environment(\.locale) private var locale

    var body: some View {
        FormsLibraryContentView(viewModel: FormsLibraryViewModel(
            forms: forms, professions: { [profile] in profile.profile?.professions ?? [] },
            localization: AppLocalization(locale: locale), health: vault?.repository,
            responses: responses, clients: vault?.repository, links: links, toasts: toasts
        ), onSeeAll: navigation.map { navigation in { navigation.openClientsToReview() } })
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
