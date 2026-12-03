//
//  HomeMoment.swift
//  BelloHub
//

import Foundation

/// Where the day stands, as Home's card and its actions need it: nothing ahead, a visit on another day, a visit today,
/// or one under way. One reading of `AgendaDigest`, so the card and the actions never disagree. Pure.
struct HomeMoment: Equatable, Sendable {
    /// How long before a visit "Last time" joins its card.
    static let lastTimeMinutes = 10

    var hasVisit = false
    var isToday = false
    var isInProgress = false
    var minutesUntil = 0
    /// Late is for a visit of today that still holds its time, of a client still in her list (JOURNEY-05).
    var canTellLate = false

    /// Ten minutes before, she reads what she did last time; during the visit the card is short again.
    var showsLastTime: Bool { isToday && !isInProgress && minutesUntil <= Self.lastTimeMinutes }
}

extension HomeMoment {
    init(_ digest: AgendaDigest) {
        guard let next = digest.nextVisit else {
            self.init()
            return
        }
        self.init(
            hasVisit: true, isToday: digest.nextIsToday, isInProgress: digest.nextIsInProgress,
            minutesUntil: digest.minutesUntilNext,
            canTellLate: digest.nextIsToday && next.appointment.status.holdsTime && next.client != nil
        )
    }
}
