//
//  CalendarMirrorChoice.swift
//  BelloHub
//

import Foundation

/// W4 (docs/plans/multi-device-2026-12.md): which "Bello Hub" calendar the write-through (7.6) uses when there are
/// several. The calendar lives in her default account, iCloud for most, so it syncs: two devices switched on before
/// iCloud caught up each made one, and every visit showed twice on both. The one holding the oldest event wins (the
/// first device to write; creation dates are the same on every device, calendar identifiers are not), the others are
/// removed with their events, so both devices settle on the same one. Pure, no EventKit.
enum CalendarMirrorChoice {
    struct Candidate: Equatable, Sendable {
        let identifier: String
        /// The creation date of its oldest event; nil when it is empty.
        let oldestEvent: Date?
    }

    /// The calendar to keep and the ones to remove; nil to keep when there is none.
    static func choose(_ candidates: [Candidate]) -> (keep: String?, remove: [String]) {
        let ordered = candidates.sorted {
            ($0.oldestEvent ?? .distantFuture, $0.identifier) < ($1.oldestEvent ?? .distantFuture, $1.identifier)
        }
        guard let kept = ordered.first else { return (nil, []) }
        return (kept.identifier, ordered.dropFirst().map(\.identifier))
    }
}
