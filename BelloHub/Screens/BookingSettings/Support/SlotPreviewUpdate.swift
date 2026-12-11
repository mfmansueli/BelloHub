//
//  SlotPreviewUpdate.swift
//  BelloHub
//

import Foundation

/// What the short "Updated: …" line under "What clients see" confirms (MR-BB8, BB9, D291): the rule she just changed,
/// so she connects the new times to it. Minimum and maximum notice never move the preview, so they have none.
enum SlotPreviewUpdate: Equatable, Sendable {
    /// Start times every N minutes (0 is "match the service").
    case step(Int)
    case compact(Bool)

    var words: LocalizedStringResource {
        switch self {
        case .step(let minutes):
            LocalizedStringResource(
                "bookingSettings.preview.updatedStep", defaultValue: "Updated: starts every \(minutes) min"
            )
        case .compact(true):
            LocalizedStringResource("bookingSettings.preview.updatedCompactOn")
        case .compact(false):
            LocalizedStringResource("bookingSettings.preview.updatedCompactOff")
        }
    }
}
