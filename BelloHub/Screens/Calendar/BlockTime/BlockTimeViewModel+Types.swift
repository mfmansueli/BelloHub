//
//  BlockTimeViewModel+Types.swift
//  BelloHub
//

import Foundation

extension BlockTimeViewModel {
    /// What a finished block did, for the confirmation.
    struct Outcome: Equatable {
        var blockedDays: Int
        /// The visits cancelled, so each client can be told.
        var cancelled: [Appointment]
        /// Visits that could not be cancelled (the block itself was saved).
        var failedCancellations: Int
        /// The visits that stay booked inside the blocked time.
        var kept: [Appointment]
    }

    enum Phase: Equatable {
        case editing
        case done(Outcome)
        /// The block she opened was removed (edit mode).
        case removed
    }

    /// "Whole day" or "Some hours" of the segmented control.
    enum ScopeChoice: String, CaseIterable, Identifiable {
        case wholeDay
        case someHours
        var id: String { rawValue }
    }
}
