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
        /// JOURNEY-07: a client she paused tried to book; the app syncs the inbox, which reads the tries.
        case bookingAttempt
        /// D346 (K6): a new device wants her vault key. A hint only: the app reads the open requests itself and never
        /// acts on the payload.
        case keyRequest
    }

    /// What happened to a booking (`data.event`, a word from the server's closed list); nil for other kinds and for
    /// pushes from servers that predate it.
    enum BookingEvent: String, Sendable {
        case new
        case request
        case moved
        case cancelled
    }

    let kind: Kind
    let id: String?
    let bookingEvent: BookingEvent?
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
        bookingEvent = kind == .booking ? (userInfo["event"] as? String).flatMap(BookingEvent.init(rawValue:)) : nil
    }

    init(
        kind: Kind, id: String? = nil, wasOpened: Bool = false, alerted: Bool = false,
        bookingEvent: BookingEvent? = nil
    ) {
        self.kind = kind
        self.id = id
        self.wasOpened = wasOpened
        self.alerted = alerted
        self.bookingEvent = bookingEvent
    }

    /// JOURNEY-03: the client moved or canceled this booking, so the "about to start" alert planned for its visit is
    /// out of date. The booking id, when there is one to look for.
    var outdatedVisitAlertBookingID: String? {
        guard kind == .booking, bookingEvent == .moved || bookingEvent == .cancelled else { return nil }
        return id
    }

    /// Posts the event to `PushService`, which syncs. Opening the tapped item is `NotificationTapService`'s (T1).
    func post() {
        NotificationCenter.default.post(name: Self.notificationName, object: nil, userInfo: [Self.userInfoKey: self])
    }

    static func from(_ notification: Notification) -> PushEvent? {
        notification.userInfo?[userInfoKey] as? PushEvent
    }
}
