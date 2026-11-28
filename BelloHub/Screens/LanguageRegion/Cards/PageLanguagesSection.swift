//
//  PageLanguagesSection.swift
//  BelloHub
//

import SwiftUI

/// The languages a client can pick on her booking page (D108): one row ("Deutsch + English", or "4 languages") that
/// pushes the fourteen localizations to tick until Done. Her business language is always on: it shows ticked, says so
/// under its name, and a tap on it changes nothing (`LanguageRegionRules.toggling`).
struct PageLanguagesSection: View {
    let viewModel: LanguageRegionViewModel

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            ListCard(dividerInset: Spacing.md) {
                ChoiceLink(
                    title: LocalizedStringResource("languageRegion.section.pageLanguages"),
                    value: summary,
                    identifier: "languageRegion.pageLanguagesRow"
                ) {
                    list
                }
            }
            FooterNote(text: "languageRegion.section.pageLanguages.subtitle", icon: .info)
        }
    }

    private var list: some View {
        ChoiceListView(
            title: LocalizedStringResource("languageRegion.section.pageLanguages"),
            options: options,
            selection: .multiple(selection),
            idPrefix: "languageRegion.pageLanguage"
        )
    }

    /// The business language says it is always on, in place of its translated name.
    private var options: [ChoiceOption<AppLocalization>] {
        let business = String(interface: LocalizedStringResource("languageRegion.pageLanguage.business"))
        return LanguageChoiceOptions.make(locale: locale).map { option in
            guard option.id == viewModel.draft.localization else { return option }
            return ChoiceOption(id: option.id, title: option.title, subtitle: business, identifier: option.identifier)
        }
    }

    /// The page languages in their order, the business language first.
    private var summary: String? {
        let names = viewModel.draft.bookingLocaleIDs.compactMap { AppLocalization(rawValue: $0)?.nativeName }
        return ChoiceSummary.make(names).text(locale: locale) { count in
            LocalizedStringResource("languageRegion.pageLanguages.count", defaultValue: "\(count) languages")
        }
    }

    /// Each change toggles one language; the rule ignores the business language, so it stays ticked.
    private var selection: Binding<Set<AppLocalization>> {
        Binding(
            get: { Set(AppLocalization.allCases.filter(viewModel.isOnPage)) },
            set: { chosen in
                let current = Set(AppLocalization.allCases.filter(viewModel.isOnPage))
                for localization in current.symmetricDifference(chosen) { viewModel.togglePageLanguage(localization) }
            }
        )
    }
}
