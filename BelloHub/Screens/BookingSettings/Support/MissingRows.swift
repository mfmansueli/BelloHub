//
//  MissingRows.swift
//  BelloHub
//

import Foundation

/// The rows of "Before going online" that a Go online with something missing lights (D261), in the list's order (link,
/// place, services, hours), so VoiceOver goes to the first one she sees. Pure: `GoOnlineMinimums` says what is
/// missing; this only finds the rows.
enum MissingRows {
    static func rows(
        for missing: [GoOnlineMinimums.Item], in readiness: BookingReadiness
    ) -> [BookingReadiness.Item] {
        let wanted = Set(missing.compactMap(\.readinessItem))
        return readiness.entries.map(\.item).filter(wanted.contains)
    }
}
