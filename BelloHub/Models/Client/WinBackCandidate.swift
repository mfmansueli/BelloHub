//
//  WinBackCandidate.swift
//  BelloHub
//

import Foundation

/// A client with no visit for a long time and nothing booked.
struct WinBackCandidate: Equatable, Identifiable, Sendable {
    var id: UUID { clientID }
    let clientID: UUID
    let lastVisit: Date
    let daysSinceLastVisit: Int
    /// The days away from which she counts as "not back": 60, later for a service whose return is further off.
    var thresholdDays = FollowUpPlanner.winBackDays
}
