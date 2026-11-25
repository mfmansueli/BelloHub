//
//  TreatmentFlowViewModel+Formatting.swift
//  BelloHub
//

import Foundation

extension TreatmentFlowViewModel {
    /// Dates and numbers in her language, in the business time zone.
    var formatters: Formatters {
        let zone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: zone, currencyCode: profile.profile?.currencyCode ?? "USD")
    }

    /// "Brazilian Glow · Sep 30, 15:00".
    var visitSubtitle: String {
        "\(BidiIsolate.wrap(serviceName)) · \(formatters.dateTime(visitDate))"
    }
}
