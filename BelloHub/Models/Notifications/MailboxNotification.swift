//
//  MailboxNotification.swift
//  BelloHub
//

import Foundation

/// The alerts of what the sealed mailbox brings: a health form ("Health form received"), a check-in ("Check-in
/// received") and a data request ("Data request received", HOME-03), the last two only while her "Client check-ins"
/// switch is on. Generic: no name, no answer, no feeling, never whether a copy or a deletion is asked. All wait for the
/// end of her quiet hours, read on the phone's own clock because quiet hours follow where she sleeps. Since D67 they
/// are the fallback of the server's alert (`MailboxLocalAlert`). Pure: `now` and the calendar are parameters.
enum MailboxNotification {
    static let threadID = "bello.mailbox"

    static func healthForm(itemID: String, clientID: UUID, prefs: NotificationPrefs, now: Date, calendar: Calendar)
        -> LocalAlert {
        LocalAlert(
            id: "bello.mailbox.\(itemID)", threadID: threadID,
            title: String(interface: LocalizedStringResource(
                "push.mailbox.form.title", defaultValue: "Health form received"
            )),
            body: String(interface: LocalizedStringResource(
                "push.mailbox.form.body", defaultValue: "A client sent a health form."
            )),
            // A tap opens the client's record, where the form now is (T1).
            userInfo: NotificationRoute.userInfo(local: NotificationRoute.healthFormKind, id: clientID.uuidString),
            deliverAt: deliveryDate(.formReceived, prefs: prefs, now: now, calendar: calendar)
        )
    }

    /// Nil when her "Client check-ins" switch is off: the check-in then waits on Alerts without a sound.
    static func checkIn(itemID: String, prefs: NotificationPrefs, now: Date, calendar: Calendar) -> LocalAlert? {
        guard prefs.clientCheckIns else { return nil }
        return LocalAlert(
            id: "bello.checkIn.\(itemID)", threadID: threadID,
            title: String(interface: LocalizedStringResource(
                "push.mailbox.checkIn.title", defaultValue: "Check-in received"
            )),
            body: String(interface: LocalizedStringResource(
                "push.mailbox.checkIn.body", defaultValue: "A client sent a check-in after a visit."
            )),
            // A tap opens its card on Alerts, where she reads it and marks it handled.
            userInfo: NotificationRoute.userInfo(local: NotificationRoute.checkInKind, id: itemID),
            deliverAt: deliveryDate(.clientCheckIn, prefs: prefs, now: now, calendar: calendar)
        )
    }

    /// A client asked for a copy of their data or for its deletion (HOME-03). Nil when her "Client check-ins" switch is
    /// off: the request then waits on Alerts without a sound, like a check-in.
    static func dataRequest(itemID: String, prefs: NotificationPrefs, now: Date, calendar: Calendar) -> LocalAlert? {
        guard prefs.clientCheckIns else { return nil }
        return LocalAlert(
            id: "bello.dataRequest.\(itemID)", threadID: threadID,
            title: String(interface: LocalizedStringResource(
                "push.mailbox.dataRequest.title", defaultValue: "Data request received"
            )),
            body: String(interface: LocalizedStringResource(
                "push.mailbox.dataRequest.body", defaultValue: "A client asked about their data."
            )),
            // A tap opens its card on Alerts, where Export their data and Delete their data are.
            userInfo: NotificationRoute.userInfo(local: NotificationRoute.dataRequestKind, id: itemID),
            deliverAt: deliveryDate(.clientCheckIn, prefs: prefs, now: now, calendar: calendar)
        )
    }

    /// Nil (now) outside quiet hours; otherwise the moment they end.
    static func deliveryDate(_ kind: AlertKind, prefs: NotificationPrefs, now: Date, calendar: Calendar) -> Date? {
        NotificationPlanner.deliveryDate(
            kind: kind, fireAt: now, visitStartsAt: nil, window: prefs.quietHours, calendar: calendar
        ).flatMap { $0 > now ? $0 : nil }
    }
}
