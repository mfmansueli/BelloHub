//
//  LocalNotificationKind.swift
//  BelloHub
//

import Foundation

/// The notifications the iPhone schedules for the professional on its own (no server involved).
enum LocalNotificationKind: String, CaseIterable, Sendable {
    case nextVisit
    case birthday
    case dailySummary
    case remindersReady
    case recordsToWrite
    /// "Remind me tomorrow" to check in on a client after a reaction.
    case checkInReminder
    case followUpsDue

    /// What quiet hours decide on (`QuietHours`).
    var alertKind: AlertKind {
        switch self {
        case .nextVisit: .nextVisit
        case .birthday: .birthday
        case .dailySummary: .dailySummary
        case .remindersReady: .remindersReady
        // Not urgent, like "reminders ready": quiet hours hold it.
        case .recordsToWrite: .remindersReady
        // She asked for it, but it is not urgent: quiet hours hold it.
        case .checkInReminder: .remindersReady
        case .followUpsDue: .followUpsDue
        }
    }

    /// Groups the kind on the lock screen.
    var threadID: String { "bello.\(rawValue)" }
}
