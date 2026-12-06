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
    /// "5 messages to send" (D176): the send queue has messages due.
    case messagesToSend
    /// A patch test saved with "See later" is ready to read (D188 H2.6). Generic: no client name.
    case patchTestCheck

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
        // Like "reminders ready", which it replaces while it is on: quiet hours hold it.
        case .messagesToSend: .remindersReady
        // She chose "See later": not urgent, quiet hours hold it.
        case .patchTestCheck: .remindersReady
        }
    }

    /// Shown while she is in the app. "Messages to send" is not: Alerts already shows them (D176).
    var showsInApp: Bool { self != .messagesToSend }

    /// Groups the kind on the lock screen.
    var threadID: String { "bello.\(rawValue)" }
}
