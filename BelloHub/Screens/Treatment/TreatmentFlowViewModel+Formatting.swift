//
//  TreatmentFlowViewModel+Formatting.swift
//  BelloHub
//

import Foundation

extension TreatmentFlowViewModel {
    var serviceName: String {
        let name = chosenServiceName ?? appointment?.serviceName ?? savedRecord?.serviceName ?? ""
        return name.isEmpty ? names.serviceFallback : name
    }

    /// The service she chose, with its options when she ticked some (D183). A service with options and none ticked
    /// yet keeps the name the visit already has (a reopened draft, a booking), so nothing she picked is lost.
    private var chosenServiceName: String? {
        guard let service else { return nil }
        guard ServiceOptionRules.hasOptions(service), serviceOptionIDs.isEmpty else {
            return ServiceChooserRules.summary(of: service, options: serviceOptionIDs)
        }
        return savedRecord?.serviceName ?? appointment?.serviceName ?? service.name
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
