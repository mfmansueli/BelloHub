//
//  TreatmentFlowViewModel+Formatting.swift
//  BelloHub
//

import Foundation

extension TreatmentFlowViewModel {
    var serviceName: String {
        let name = service?.name ?? appointment?.serviceName ?? savedRecord?.serviceName ?? ""
        return name.isEmpty ? names.serviceFallback : name
    }

    /// Dates and numbers in her language, in the business time zone.
    var formatters: Formatters {
        let zone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: zone, currencyCode: profile.profile?.currencyCode ?? "USD")
    }

    /// The iPhone's clock, for what just happened on it: "Draft saved at 00:07" must match the status bar even when
    /// the business is in another time zone.
    var phoneClock: Formatters { formatters.onPhoneClock(phoneZone()) }

    /// "Brazilian Glow · Sep 30, 15:00".
    var visitSubtitle: String {
        "\(BidiIsolate.wrap(serviceName)) · \(formatters.dateTime(visitDate))"
    }
}
