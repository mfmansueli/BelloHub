//
//  PhoneCountryChoices.swift
//  BelloHub
//

import Foundation

/// The rows of the country list of a phone field: every country of the engine, named in the interface language, the
/// suggested one first and the rest by name. Pure.
struct PhoneCountryChoices {
    struct Choice: Identifiable, Equatable {
        let country: PhoneCountry
        let name: String

        var id: String { country.code }
        var flag: String { CountryFlag.emoji(country.code) }
        /// "+55", left to right in every language.
        var shownCode: String { BidiIsolate.wrapLeftToRight("+\(country.callingCode)") }
    }

    let choices: [Choice]

    init(countries: [PhoneCountry], suggested: String?, locale: Locale) {
        let named = countries
            .map { Choice(country: $0, name: Self.name(of: $0.code, locale: locale)) }
            .sorted { $0.name.compare($1.name, options: [.caseInsensitive, .diacriticInsensitive],
                                      range: nil, locale: locale) == .orderedAscending }
        choices = named.filter { $0.id == suggested } + named.filter { $0.id != suggested }
    }

    static func name(of code: String, locale: Locale) -> String {
        locale.localizedString(forRegionCode: code) ?? code
    }

    /// Her word in the name, or the start of the calling code ("55", "+55", in any digits).
    static func matches(_ choice: Choice, query: String) -> Bool {
        let code = DigitNormalizer.ascii(query).filter { !$0.isWhitespace && $0 != "+" }
        if !code.isEmpty, code.allSatisfy({ $0.isASCII && $0.isNumber }) {
            return choice.country.callingCode.hasPrefix(code)
        }
        return ChoiceSearch.matches([choice.name], query: query)
    }
}
