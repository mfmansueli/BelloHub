//
//  ConsentServiceRules.swift
//  BelloHub
//

import Foundation

/// F6 "Suggested in services" (D251), with no IO: the services whose "Suggested" consent (F18, D247) is this one, by
/// name. A service she switched off still points at it, so it is listed too: opening it is how she changes it.
enum ConsentServiceRules {
    static func suggesting(_ consentID: UUID, in services: [Service], locale: Locale) -> [Service] {
        services
            .filter { $0.suggestedConsentID == consentID }
            .sorted {
                let order = $0.name.compare($1.name, options: [.caseInsensitive, .diacriticInsensitive], locale: locale)
                return order == .orderedSame ? $0.id.uuidString < $1.id.uuidString : order == .orderedAscending
            }
    }
}
