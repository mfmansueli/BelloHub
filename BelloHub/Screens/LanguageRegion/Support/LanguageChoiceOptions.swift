//
//  LanguageChoiceOptions.swift
//  BelloHub
//

import Foundation

/// The rows of the language lists of Language and region (D108): every localization by its own name ("Deutsch"),
/// with its name in the app's language under it when that reads differently ("German"), as the language list of
/// iOS Settings does. The search reads both lines, so she finds a language either way. Pure.
enum LanguageChoiceOptions {
    static func make(locale: Locale) -> [ChoiceOption<AppLocalization>] {
        AppLocalization.allCases.map { localization in
            ChoiceOption(
                id: localization, title: localization.nativeName, subtitle: translated(localization, locale),
                identifier: localization.rawValue
            )
        }
    }

    /// The language's name in the app's language, or nil when it is the same words as its own name.
    static func translated(_ localization: AppLocalization, _ locale: Locale) -> String? {
        guard let name = locale.localizedString(forIdentifier: localization.rawValue) else { return nil }
        let same = name.compare(
            localization.nativeName, options: [.caseInsensitive, .diacriticInsensitive], locale: locale
        ) == .orderedSame
        return same ? nil : name
    }
}
