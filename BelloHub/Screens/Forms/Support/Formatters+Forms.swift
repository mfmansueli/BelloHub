//
//  Formatters+Forms.swift
//  BelloHub
//

import Foundation

extension Formatters {
    /// The dates of the forms screens: her business time zone, the phone's while the profile is not loaded.
    @MainActor
    static func forms(profile: ProfileService?, locale: Locale) -> Formatters {
        let timeZone = profile?.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: timeZone, currencyCode: profile?.profile?.currencyCode ?? "USD")
    }
}
