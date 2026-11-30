//
//  LegalEffectiveDate.swift
//  BelloHub
//

import Foundation

/// The `{{EFFECTIVE_DATE}}` of a legal notice: the month and year of its version, in the notice's language.
enum LegalEffectiveDate {
    /// `2026-10` or `2026-10-2` in `pt-BR` gives "outubro de 2026". The same rule as `effectiveDate(version,
    /// localization)` in `web/scripts/build-legal.ts` (a long month and the year, Gregorian, UTC), so the app and the
    /// booking page date a text alike; only the system's own locale data can differ in a spelling. Arabic writes
    /// Western digits, as everywhere (`LocaleDigits`, D124). A version that does not start with a year and a valid
    /// month is shown as written.
    static func text(version: String, localization: String) -> String {
        let parts = version.split(separator: "-", omittingEmptySubsequences: false)
        guard parts.count >= 2, let year = Int(parts[0]), let month = Int(parts[1]), (1...12).contains(month) else {
            return version
        }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        guard let date = calendar.date(from: DateComponents(year: year, month: month, day: 1)) else { return version }
        let locale = LocaleDigits.westernInArabic(Locale(identifier: localization))
        let style = Date.FormatStyle(date: .omitted, time: .omitted, locale: locale, calendar: calendar, timeZone: .gmt)
        return date.formatted(style.month(.wide).year())
    }
}
