//
//  NotificationRoute.swift
//  BelloHub
//

import Foundation

/// What a tapped notification is about, read from its payload (T1: every tap opens its item). Server pushes carry
/// `kind`, `id` and, for a booking, `event` (API.md section 7, `handleBookingWritten`); the iPhone's own notifications
/// carry `local` and, when they are about one thing, `id`. Never a name: the payload is as generic as the text.
/// `NotificationDestination` turns a route into a tab and a screen; adding a route means a case here and one there.
enum NotificationRoute: Equatable, Sendable {
    /// A booking that waits for her approval (`event == "request"`).
    case bookingRequest(id: String)
    /// Any other booking event (new, moved, cancelled, confirmed, late): its visit, by the server's booking id.
    case booking(id: String)
    /// A client asked to move a booking, by the booking id the server sends.
    case rescheduleRequest(bookingID: String)
    case waitlist
    /// The mailbox, a push without an id, anything that only the Alerts tab can show.
    case alerts
    /// A visit of hers, by its id in the vault ("next visit").
    case appointment(id: UUID)
    /// One client's record ("health form received").
    case client(id: UUID)
    /// The follow-up queue on one filter ("reminders ready", birthdays).
    case followUps(FollowUpFilter)
    /// Today's calendar ("daily summary").
    case calendarToday
    /// The records she still owes ("records to write"), listed on Alerts.
    case recordsOwed
    /// One item a client sent through her link ("Check-in received", or the server's "Something new from a client"), by
    /// its mailbox item id: its card in Alerts.
    case mailboxItem(id: String)

    static let serverKindKey = "kind"
    static let localKindKey = "local"
    static let idKey = "id"
    static let eventKey = "event"
    /// The local alert of a health form that arrived through the mailbox (`MailboxService`).
    static let healthFormKind = "healthForm"
    /// The local alert of a client's check-in that arrived through the mailbox: a tap opens its card on Alerts.
    static let checkInKind = "checkIn"
    /// The local alert of a client's data request (copy or deletion): a tap opens its card on Alerts.
    static let dataRequestKind = "dataRequest"

    /// The route of a tapped notification; nil when the payload is not one of ours.
    init?(userInfo: [AnyHashable: Any]) {
        let id = (userInfo[Self.idKey] as? String).flatMap { $0.isEmpty ? nil : $0 }
        if let raw = userInfo[Self.serverKindKey] as? String, let kind = ServerKind(rawValue: raw) {
            self = Self.server(kind, id: id, event: userInfo[Self.eventKey] as? String)
        } else if let local = userInfo[Self.localKindKey] as? String, let route = Self.local(local, id: id) {
            self = route
        } else {
            return nil
        }
    }

    /// The payload of one of the iPhone's own notifications.
    static func userInfo(local kind: String, id: String? = nil) -> [String: String] {
        var info = [localKindKey: kind]
        if let id { info[idKey] = id }
        return info
    }

    // MARK: - Private

    /// The server's push kinds (the same strings as `PushEvent.Kind`, which Models cannot see).
    private enum ServerKind: String {
        case booking, bookingLate, bookingConfirmed, rescheduleRequest, waitlist, mailbox
    }

    private static func server(_ kind: ServerKind, id: String?, event: String?) -> NotificationRoute {
        switch kind {
        case .booking:
            guard let id else { return .alerts }
            return event == "request" ? .bookingRequest(id: id) : .booking(id: id)
        case .bookingLate, .bookingConfirmed:
            return id.map { .booking(id: $0) } ?? .alerts
        case .rescheduleRequest:
            return id.map { .rescheduleRequest(bookingID: $0) } ?? .alerts
        case .waitlist:
            return .waitlist
        case .mailbox:
            // D67: the generic alert of a new sealed item opens its card on Alerts once the phone has opened it.
            return id.map { .mailboxItem(id: $0) } ?? .alerts
        }
    }

    private static func local(_ kind: String, id: String?) -> NotificationRoute? {
        if kind == healthFormKind {
            return id.flatMap(UUID.init(uuidString:)).map { .client(id: $0) } ?? .alerts
        }
        if kind == checkInKind || kind == dataRequestKind {
            return id.map { .mailboxItem(id: $0) } ?? .alerts
        }
        switch LocalNotificationKind(rawValue: kind) {
        case .nextVisit: return id.flatMap(UUID.init(uuidString:)).map { .appointment(id: $0) } ?? .calendarToday
        case .birthday: return .followUps(.birthdays)
        case .dailySummary: return .calendarToday
        case .remindersReady: return .followUps(.reminders)
        case .recordsToWrite: return .recordsOwed
        case .checkInReminder: return id.flatMap(UUID.init(uuidString:)).map { .client(id: $0) } ?? .alerts
        case .followUpsDue: return .followUps(.returns)
        case nil: return nil
        }
    }
}
