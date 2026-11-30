//
//  PersonalizationView.swift
//  BelloHub
//

import SwiftUI

/// More › "Respostas salvas" (D130), and one of its lists when `list` is given. Reads the Services from the environment
/// and hands them to the screens, which own the ViewModel.
struct PersonalizationView: View {
    var list: SavedAnswerList?

    @Environment(ProfileService.self) private var profile
    @Environment(OptionCatalogService.self) private var options
    @Environment(ToastService.self) private var toasts
    /// Optional so a preview without a vault still builds; without it the answers show without their counts.
    @Environment(VaultService.self) private var vault: VaultService?
    @Environment(\.locale) private var locale

    var body: some View {
        if let list {
            SavedAnswerListView(list: list, viewModel: makeViewModel())
        } else {
            SavedAnswersContentView(viewModel: makeViewModel())
        }
    }

    private func makeViewModel() -> SavedAnswersViewModel {
        let localization = AppLocalization(resolving: locale)
        let catalog = (try? ProfessionCatalog.loadBundled(localization: localization))
            ?? ProfessionCatalog(localization: localization.rawValue, status: "needs_review", entries: [])
        return SavedAnswersViewModel(
            profile: profile, options: options, catalog: catalog, records: vault?.repository, toasts: toasts
        )
    }
}

#Preview {
    let vault = VaultService(repository: nil)
    NavigationStack { PersonalizationView() }
        .environment(ProfileService(vault: vault))
        .environment(OptionCatalogService(vault: vault))
        .environment(ToastService())
}
