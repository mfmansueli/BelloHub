//
//  OnboardingViewModel+Services.swift
//  BelloHub
//

import Foundation

/// The first service and the optional extras of the Services step.
extension OnboardingViewModel {
    /// The suggestion she starts with.
    var firstService: SuggestedService? {
        suggestedServices.first { $0.key == draft.firstServiceKey }
    }

    /// The other suggestions, offered as optional extras.
    var otherServices: [SuggestedService] {
        suggestedServices.filter { $0.key != draft.firstServiceKey }
    }

    func chooseFirstService(_ key: String) {
        guard key != draft.firstServiceKey, suggestedServices.contains(where: { $0.key == key }) else { return }
        updateDraft { changed in
            if let old = changed.firstServiceKey { changed.selectedServiceKeys.remove(old) }
            changed.selectedServiceKeys.insert(key)
            changed.firstServiceKey = key
        }
    }

    /// The duration of a suggested service: hers, or the catalog's.
    func minutes(of service: SuggestedService) -> Int {
        draft.serviceMinutes[service.key] ?? service.minutes
    }

    func setMinutes(_ minutes: Int, of service: SuggestedService) {
        updateDraft { $0.serviceMinutes[service.key] = minutes == service.minutes ? nil : minutes }
    }

    func price(of service: SuggestedService) -> Decimal? {
        draft.servicePrices[service.key]
    }

    /// A price she typed (nil clears it: prices are optional).
    func setPrice(_ amount: Decimal?, of service: SuggestedService) {
        updateDraft { $0.servicePrices[service.key] = amount }
    }

    func isServiceSelected(_ key: String) -> Bool { draft.selectedServiceKeys.contains(key) }

    /// Switches an extra suggestion on or off. The first service stays: it is changed, never removed.
    func toggleService(_ key: String) {
        guard key != draft.firstServiceKey else { return }
        updateDraft { changed in
            if changed.selectedServiceKeys.contains(key) {
                changed.selectedServiceKeys.remove(key)
            } else {
                changed.selectedServiceKeys.insert(key)
            }
        }
    }
}
