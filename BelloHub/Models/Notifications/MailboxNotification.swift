//
//  MailboxNotification.swift
//  BelloHub
//

import Foundation

/// The alerts of what the sealed mailbox brings: a health form ("Health form received"), a check-in ("Check-in
/// received", only while her "Client check-ins" switch is on) and a data request ("Data request received", HOME-03,
/// always: D71). Generic: no name, no answer, no feeling, never whether a copy or a deletion is asked. All wait for the
/// end of her quiet hours, read on the phone's own clock because quiet hours follow where she sleeps. Since D67 they
/// are the fallback of the server's alert (`MailboxLocalAlert`). Pure: `now` and the calendar are parameters.
enum MailboxNotification {
    static let threadID = "bello.mailbox"

    static func healthForm(
        itemID: String, clientID: UUID, formID: UUID? = nil, prefs: NotificationPrefs, now: Date, calendar: Calendar
    ) -> LocalAlert {
        LocalAlert(
            id: "bello.mailbox.\(itemID)", threadID: threadID,
            title: String(interface: LocalizedStringResource(
                "push.mailbox.form.title", defaultValue: "Health form received"
            )),
            body: String(interface: LocalizedStringResource(
                "push.mailbox.form.body", defaultValue: "A client sent a health form."
            )),
            // A tap opens the form's answers over the client's record (T1, P6).
            userInfo: NotificationRoute.userInfo(
                local: NotificationRoute.healthFormKind, id: clientID.uuidString, answerID: formID?.uuidString
            ),
            deliverAt: deliveryDate(.formReceived, prefs: prefs, now: now, calendar: calendar)
        )
    }

    /// D132: a client answered one of her forms through its link. Generic like the server's ("You received an
    /// answer"): never the client's name, the form's title or an answer. A tap opens the answer's review over the
    /// client's record (P6, F16), which reviews it.
    static func formAnswer(
        itemID: String, clientID: UUID, responseID: UUID? = nil, prefs: NotificationPrefs, now: Date,
        calendar: Calendar
    ) -> LocalAlert {
        LocalAlert(
            id: "bello.mailbox.\(itemID)", threadID: threadID,
            title: String(interface: LocalizedStringResource(
                "push.mailbox.formAnswer.title", defaultValue: "Form answer received"
            )),
            body: String(interface: LocalizedStringResource(
                "push.mailbox.formAnswer.body", defaultValue: "A client answered a form you sent."
            )),
            userInfo: NotificationRoute.userInfo(
                local: NotificationRoute.formAnswerKind, id: clientID.uuidString, answerID: responseID?.uuidString
            ),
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

    /// A client asked for a copy of their data or for its deletion (HOME-03). It rings whatever her "Client
    /// check-ins" switch says (D71): the request starts a legal deadline (LGPD 15 days, GDPR one month). Quiet hours
    /// still hold it.
    static func dataRequest(itemID: String, prefs: NotificationPrefs, now: Date, calendar: Calendar) -> LocalAlert {
        LocalAlert(
            id: "bello.dataRequest.\(itemID)", threadID: threadID,
            title: String(interface: LocalizedStringResource(
                "push.mailbox.dataRequest.title", defaultValue: "Data request received"
            )),
            body: String(interface: LocalizedStringResource(
                "push.mailbox.dataRequest.body", defaultValue: "A client sent a request about their data."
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
