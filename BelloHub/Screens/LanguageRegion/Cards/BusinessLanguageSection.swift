//
//  BusinessLanguageSection.swift
//  BelloHub
//

import SwiftUI

/// The language of her messages and page, apart from the region (a Spanish speaker in the United States): one row
/// that pushes the fourteen localizations (D108). Changing it keeps it on the page (`LanguageRegionRules`).
struct BusinessLanguageSection: View {
    let viewModel: LanguageRegionViewModel

    @Environment(\.locale) private var locale

    var body: some View {
        SettingsSection(
            title: "languageRegion.section.language", subtitle: "languageRegion.section.language.subtitle"
        ) {
            ListCard(dividerInset: Spacing.md) {
                ChoiceLink(
                    title: LocalizedStringResource("languageRegion.language"),
                    value: viewModel.draft.localization.nativeName,
                    identifier: "languageRegion.languageMenu"
                ) {
                    list
                }
            }
        }
    }

    private var list: some View {
        ChoiceListView(
            title: LocalizedStringResource("languageRegion.language"),
            options: LanguageChoiceOptions.make(locale: locale),
            selection: .single(Binding(
                get: { viewModel.draft.localization },
                set: { localization in if let localization { viewModel.choose(localization) } }
            )),
            idPrefix: "languageRegion.language"
        )
    }
}
