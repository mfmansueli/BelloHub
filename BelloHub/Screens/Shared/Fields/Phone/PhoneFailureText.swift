//
//  PhoneFailureText.swift
//  BelloHub
//

import Foundation

/// What every phone field says for a number that cannot be kept: one owner, so no two screens say it differently. It
/// never quotes the number. A phone rule that could not be loaded never reads as a wrong number.
enum PhoneFailureText {
    /// `country` is the one beside the number: the words name it when the number is not used there.
    static func resource(
        _ reason: PhoneFailureReason?, country: String? = nil, locale: Locale
    ) -> LocalizedStringResource? {
        guard let reason else { return nil }
        return words(reason, country: country, locale: locale).localized(in: locale)
    }

    private static func words(
        _ reason: PhoneFailureReason, country: String?, locale: Locale
    ) -> LocalizedStringResource {
        switch reason {
        case .empty, .incomplete, .tooShort:
            // Brazilians often leave the DDD out when they write a local number.
            country == "BR" ? "phone.error.incompleteAreaCode" : "phone.error.incomplete"
        case .tooLong, .inputTooLong: "phone.error.tooLong"
        case .unknownCallingCode, .nonGeographic: "phone.error.unknownCode"
        case .noCountry: "phone.error.noCountry"
        case .ambiguousPrefix: "phone.error.startWithPlus"
        case .extension, .unsupportedText, .multiplePlus, .multipleNumbers: "phone.error.extraText"
        case .invalidForCountry: notUsed(in: country, locale: locale)
        case .notAContactType: "phone.error.notAContact"
        case .needsData, .engineUnavailable: "phone.error.notChecked"
        }
    }

    private static func notUsed(in country: String?, locale: Locale) -> LocalizedStringResource {
        guard let country else { return "phone.error.notUsed" }
        let name = BidiIsolate.wrap(PhoneCountryChoices.name(of: country, locale: locale))
        return LocalizedStringResource(
            "phone.error.notUsedIn", defaultValue: "This number doesn't fit the country: \(name). Check both."
        )
    }
}
