//
//  BookingSetup+Place.swift
//  BelloHub
//

import Foundation

extension BookingSetup {
    /// Where she sees clients in one line, by her mode (D115): her place's address, the area she covers, or both
    /// ("Rua Augusta 1200, São Paulo · Zona Sul"); nil while the mode's part is still empty. The readiness checklist
    /// and Booking page's row both read it, so they say the same thing. Pure.
    var placeSummary: String? {
        let mode = resolvedWorkplaceMode
        let address = mode.hasPlace ? location.flatMap { location in
            BusinessLocationFormat.isComplete(location) ? BusinessLocationFormat.oneLine(location) : nil
        } : nil
        let area = mode.visitsHomes ? serviceArea.flatMap { $0.isEmpty ? nil : $0 } : nil
        let parts = [address, area].compactMap { $0 }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }
}
