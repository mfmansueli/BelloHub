//
//  RegionPhrase.swift
//  BelloHub
//

import Foundation

/// A business country inside a sentence, with its article where the language uses one ("Suggestions for the United
/// States", "Sugestões para o Brasil"). Its own texts: the system's country names have no article.
enum RegionPhrase {
    static func text(for code: String, locale: Locale = InterfaceLocale.current) -> String {
        let key = "regionPhrase.\(code)"
        var resource = LocalizedStringResource(String.LocalizationValue(key))
        resource.locale = locale
        let text = String(localized: resource)
        return text == key ? locale.localizedString(forRegionCode: code) ?? code : text
    }
}
