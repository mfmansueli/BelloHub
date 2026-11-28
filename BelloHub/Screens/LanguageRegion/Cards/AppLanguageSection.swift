//
//  AppLanguageSection.swift
//  BelloHub
//

import SwiftUI

/// The first section of Language and region: the language of the app itself (routine-a item 1), apart from the
/// language of her messages and page. One row that pushes "Same as iPhone" and the fourteen localizations (D108).
/// Applied at once, without Save: it is a setting of this iPhone, not of the business, and every open screen
/// follows it.
struct AppLanguageSection: View {
    @Environment(InterfaceLanguageService.self) private var interfaceLanguage
    @Environment(\.locale) private var locale

    var body: some View {
        SettingsSection(
            title: "languageRegion.section.appLanguage", subtitle: "languageRegion.section.appLanguage.subtitle"
        ) {
            ListCard(dividerInset: Spacing.md) {
                ChoiceLink(
                    title: LocalizedStringResource("languageRegion.language"), value: chosenName,
                    identifier: "languageRegion.appLanguageMenu"
                ) {
                    list
                }
            }
            FooterNote(text: "languageRegion.appLanguage.system.note", icon: .info)
                .padding(.top, Spacing.xs)
        }
    }

    /// "Same as iPhone" is the list's none row: no language of its own.
    private var list: some View {
        ChoiceListView(
            title: LocalizedStringResource("languageRegion.language"),
            options: LanguageChoiceOptions.make(locale: locale),
            selection: .single(selection),
            idPrefix: "languageRegion.appLanguage",
            noneTitle: systemName
        )
    }

    private var systemName: String {
        LocalizedStringResource("languageRegion.appLanguage.system").resolved(in: locale)
    }

    /// The chosen language as the list shows it.
    private var chosenName: String {
        switch interfaceLanguage.choice {
        case .system: systemName
        case .fixed(let localization): localization.nativeName
        }
    }

    private var selection: Binding<AppLocalization?> {
        Binding(
            get: {
                if case .fixed(let localization) = interfaceLanguage.choice { return localization }
                return nil
            },
            set: { localization in interfaceLanguage.choose(localization.map(InterfaceLanguage.fixed) ?? .system) }
        )
    }
}

#Preview {
    NavigationStack { ScrollView { AppLanguageSection().padding() } }
        .environment(InterfaceLanguageService(defaults: .standard, systemDefaults: nil))
}
