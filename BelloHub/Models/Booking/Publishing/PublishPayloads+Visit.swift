//
//  PublishPayloads+Visit.swift
//  BelloHub
//

import Foundation

/// Where she sees clients, as the page receives it (D115, w5-onb contract: `visitMode`, `serviceArea`, `city`).
extension PublishPayloads {
    /// Whether the server takes the three fields yet. `publishProfile` refuses unknown keys, and `visitMode` and
    /// `serviceArea` arrive with HOME-1's server change; until that is deployed, sending them would refuse the whole
    /// page. Turn it on in the change that merges HOME-1's schema (`schemas.json` then lists both fields, and
    /// `PublishVisitPayloadTests` checks the request against it).
    static let sendsVisitFields = false

    struct VisitFields: Equatable, Sendable {
        var visitMode: String?
        var serviceArea: String?
        var city: String?
    }

    /// The three fields from her setup: trimmed, an empty text left out, each within the server's 80 characters. The
    /// area goes only when she visits clients at home, the city only when she has a place.
    static func visitFields(_ setup: BookingSetup) -> VisitFields {
        let mode = setup.resolvedWorkplaceMode
        let area = mode.visitsHomes ? cleaned(setup.serviceArea, limit: BookingSetup.serviceAreaLimit) : nil
        let city = mode.hasPlace ? cleaned(setup.location?.city, limit: BusinessLocation.cityLimit) : nil
        return VisitFields(visitMode: mode.rawValue, serviceArea: area, city: city)
    }

    private static func cleaned(_ text: String?, limit: Int) -> String? {
        let trimmed = BusinessLocationFormat.clean(text ?? "")
        return trimmed.isEmpty ? nil : String(trimmed.prefix(limit))
    }
}
