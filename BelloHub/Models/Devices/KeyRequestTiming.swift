//
//  KeyRequestTiming.swift
//  BelloHub
//

import Foundation

/// The 10 minutes of a request (D343), one owner for the countdown both screens show. Pure, with `now` passed in.
enum KeyRequestTiming {
    /// How often the new device asks the server (API.md 6.9: both screens show the number at about the same moment).
    static let pollInterval: Duration = .seconds(2)
    /// What the new device keeps of a join record on her device: the request's life.
    static let lifetime: TimeInterval = 10 * 60

    /// Whole minutes left, rounded up, never below 1 while the request is open.
    static func minutesLeft(until expiresAt: Date, now: Date) -> Int {
        let seconds = expiresAt.timeIntervalSince(now)
        guard seconds > 0 else { return 0 }
        return max(1, Int((seconds / 60).rounded(.up)))
    }

    static func isExpired(_ expiresAt: Date, now: Date) -> Bool { expiresAt <= now }
}
