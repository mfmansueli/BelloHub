//
//  PlannedNotification.swift
//  BelloHub
//

import Foundation

/// A local notification the planner decided on. Its text is generic by construction: `NotificationTexts` has no way to
/// receive a client's or a service's name (docs/06-PRIVACY-SECURITY.md section 8).
struct PlannedNotification: Equatable, Identifiable, Sendable {
    /// Every identifier starts with this, so the scheduler replaces only its own notifications.
    static let identifierPrefix = "bello."

    let id: String
    let kind: LocalNotificationKind
    let fireDate: Date
    let title: String
    let body: String
    /// The one thing a tap opens, when there is one (the visit of "next visit"): `NotificationRoute` reads it back.
    var targetID: String?
    /// The online booking of a "next visit" alert (JOURNEY-03): when the client moves or cancels it, the booking push
    /// finds this alert by it and removes it, even while the app is closed and the vault locked. An opaque id.
    var bookingID: String?
    /// The reaction note a check-in reminder opens (JOURNEY-14), by its opaque id.
    var noteID: String?

    static let bookingIDKey = "bookingId"

    /// The payload the scheduler attaches, so a tap opens the item (T1), and the booking id of a next-visit alert.
    var userInfo: [String: String] {
        var info = NotificationRoute.userInfo(local: kind.rawValue, id: targetID)
        if let bookingID { info[Self.bookingIDKey] = bookingID }
        if let noteID { info[NotificationRoute.noteIDKey] = noteID }
        return info
    }
}
