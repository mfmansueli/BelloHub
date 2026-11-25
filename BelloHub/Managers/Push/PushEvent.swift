//
//  PushEvent.swift
//  BelloHub
//

import Foundation

/// A push as the app understands it (API.md section 7): a kind and an id, nothing else travels. `AppDelegate` posts
/// it as a `Notification`; `PushService` turns it into a sync.
struct PushEvent: Equatable, Sendable {
    enum Kind: String, CaseIterable, Sendable {
        case booking
        case bookingLate
        case bookingConfirmed
        case rescheduleRequest
        case waitlist
        /// A new sealed item: the app syncs the mailbox. Since D67 the server's push also shows a generic alert
        /// (`alerted`); without one the app raises its own.
        case mailbox
    }

    let kind: Kind
    let id: String?
    /// True when she tapped the notification (open the inbox), false for a delivery in the background.
    let wasOpened: Bool
    /// The server showed an alert for it (`alerted: "1"`, D67): the app does not ring again for that item.
    let alerted: Bool

    static let notificationName = Notification.Name("app.bellohub.push")
    static let userInfoKey = "event"

    /// From the FCM `data` payload (`kind`, `id`); nil when the payload is not ours.
    init?(userInfo: [AnyHashable: Any], wasOpened: Bool) {
        guard let raw = userInfo["kind"] as? String, let kind = Kind(rawValue: raw) else { return nil }
        self.kind = kind
        let id = userInfo["id"] as? String
        self.id = (id?.isEmpty ?? true) ? nil : id
        self.wasOpened = wasOpened
        alerted = MailboxLocalAlert.isAlerted(userInfo)
    }

    init(kind: Kind, id: String? = nil, wasOpened: Bool = false, alerted: Bool = false) {
        self.kind = kind
        self.id = id
        self.wasOpened = wasOpened
        self.alerted = alerted
    }

    /// Posts the event to `PushService`, which syncs. Opening the tapped item is `NotificationTapService`'s (T1).
    func post() {
        NotificationCenter.default.post(name: Self.notificationName, object: nil, userInfo: [Self.userInfoKey: self])
    }

    static func from(_ notification: Notification) -> PushEvent? {
        notification.userInfo?[userInfoKey] as? PushEvent
    }
}
