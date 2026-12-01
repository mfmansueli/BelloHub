//
//  PublishPayloads+Visit.swift
//  BelloHub
//

import Foundation

/// Where she sees clients, as the page receives it (D115, w5-onb contract: `visitMode`, `serviceArea`, `city`).
extension PublishPayloads {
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
