//
//  NotificationOffer.swift
//  BelloHub
//

import Foundation

/// When the app offers to turn notifications on (routine-a, ENTRY-02). Never at launch: only once their use is clear,
/// because a visit is coming or because her booking page is online (without them, the first online booking request
/// would arrive without a sound). Only while the system has never asked: after a refusal only Settings can change it,
/// which Alerts says. Home's "Today", the booking page settings and Share your link ask the same rule. Pure.
enum NotificationOffer {
    static func shows(undecided: Bool, hasUpcomingVisit: Bool, isPageLive: Bool) -> Bool {
        undecided && (hasUpcomingVisit || isPageLive)
    }
}
