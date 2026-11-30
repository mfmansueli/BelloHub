//
//  LocaleDigits.swift
//  BelloHub
//

import Foundation

/// Arabic writes Western digits (0-9) on every surface of the product (D124). One `ar` localization serves every
/// Arabic market; the Emirates and the Maghreb already write Western digits; trade on WhatsApp and Instagram is written
/// in them; codes, phone numbers and the prices she types are Western; and the e-mails, pushes and booking page use
/// them too (`ar-u-nu-latn`). Before this, `ar_SA` and `ar_EG` gave Arabic-Indic digits next to the Western digits
/// the catalog strings carry, so one screen mixed both. Only the numbering system changes: the region keeps its
/// separators and its clock (`ar_MA` still writes `1.234,50` and 17:30). Pure, and the one owner of the rule.
enum LocaleDigits {
    /// The locale with Western digits when it speaks Arabic; any other language comes back untouched. A numbering
    /// system the locale already names (her own Numbers choice in iOS Language & Region, `@numbers=arab`) is hers and
    /// is kept.
    static func westernInArabic(_ locale: Locale) -> Locale {
        guard locale.language.languageCode?.identifier == "ar" else { return locale }
        var components = Locale.Components(locale: locale)
        guard components.numberingSystem == nil else { return locale }
        components.numberingSystem = "latn"
        // The iPhone's locale can carry a clock or a week start that lives in her preferences, not in its identifier;
        // rebuilding from the components would drop them, so they are kept when they differ from the plain locale's.
        let plain = Locale(identifier: locale.identifier)
        if locale.hourCycle != plain.hourCycle { components.hourCycle = locale.hourCycle }
        if locale.firstDayOfWeek != plain.firstDayOfWeek { components.firstDayOfWeek = locale.firstDayOfWeek }
        return Locale(components: components)
    }
}
