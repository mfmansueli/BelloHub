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
    /// One reaction note of a client, over her record (the check-in reminder, JOURNEY-14).
    case incident(clientID: UUID, incidentID: UUID)
    /// The follow-up queue on one filter ("reminders ready", birthdays).
    case followUps(FollowUpFilter)
    /// Today's calendar ("daily summary").
    case calendarToday
    /// The records she still owes ("records to write"), listed on Alerts.
    case recordsOwed
    /// One item a client sent through her link ("Check-in received", or the server's "Something new from a client"), by
    /// its mailbox item id: its card in Alerts.
    case mailboxItem(id: String)
    /// P6 (D231, F16): the review of one answer to her forms, over the client's record.
    case formResponse(clientID: UUID, responseID: UUID)
    /// One health form a client sent, over the client's record (D173).
    case healthAnswer(clientID: UUID, formID: UUID)

    static let serverKindKey = "kind"
    static let localKindKey = "local"
    static let idKey = "id"
    static let eventKey = "event"
    /// The reaction note of a check-in reminder, next to the client's id.
    static let noteIDKey = "noteId"
    /// P6: the answer (or health form) a local mailbox alert is about, next to the client's id; the alert's words stay
    /// generic, this is only where a tap lands.
    static let answerIDKey = "answerId"
    /// The local alert of a health form that arrived through the mailbox (`MailboxService`).
    static let healthFormKind = "healthForm"
    /// D132: the local alert of an answer to one of her forms: a tap opens the client's record ("Para ver").
    static let formAnswerKind = "formAnswer"
    /// The local alert of a client's check-in that arrived through the mailbox: a tap opens its card on Alerts.
    static let checkInKind = "checkIn"
    /// The local alert of a client's data request (copy or deletion): a tap opens its card on Alerts.
    static let dataRequestKind = "dataRequest"

    /// The route of a tapped notification; nil when the payload is not one of ours.
    init?(userInfo: [AnyHashable: Any]) {
        let id = (userInfo[Self.idKey] as? String).flatMap { $0.isEmpty ? nil : $0 }
        if let raw = userInfo[Self.serverKindKey] as? String, let kind = ServerKind(rawValue: raw) {
            self = Self.server(kind, id: id, event: userInfo[Self.eventKey] as? String)
        } else if let local = userInfo[Self.localKindKey] as? String,
                  let route = Self.local(
                    local, id: id, noteID: userInfo[Self.noteIDKey] as? String,
                    answerID: userInfo[Self.answerIDKey] as? String
                  ) {
            self = route
        } else {
            return nil
        }
    }

    /// The payload of one of the iPhone's own notifications.
    static func userInfo(local kind: String, id: String? = nil, answerID: String? = nil) -> [String: String] {
        var info = [localKindKey: kind]
        if let id { info[idKey] = id }
        if let answerID { info[answerIDKey] = answerID }
        return info
    }

    // MARK: - Private

    /// The server's push kinds (the same strings as `PushEvent.Kind`, which Models cannot see).
    private enum ServerKind: String {
        case booking, bookingLate, bookingConfirmed, rescheduleRequest, waitlist, mailbox, bookingAttempt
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
        case .bookingAttempt:
            // JOURNEY-07: a paused client tried to book; the try is a card on Alerts.
            return .alerts
        case .mailbox:
            // D67: the generic alert of a new sealed item opens its card on Alerts once the phone has opened it.
            return id.map { .mailboxItem(id: $0) } ?? .alerts
        }
    }

    private static func local(
        _ kind: String, id: String?, noteID: String?, answerID: String?
    ) -> NotificationRoute? {
        if kind == healthFormKind || kind == formAnswerKind {
            guard let client = id.flatMap(UUID.init(uuidString:)) else { return .alerts }
            // P6 (F16): the answer itself when the alert names it; an older alert opens the record.
            guard let answer = answerID.flatMap(UUID.init(uuidString:)) else { return .client(id: client) }
            return kind == formAnswerKind
                ? .formResponse(clientID: client, responseID: answer) : .healthAnswer(clientID: client, formID: answer)
        }
        if kind == checkInKind || kind == dataRequestKind {
            return id.map { .mailboxItem(id: $0) } ?? .alerts
        }
        return LocalNotificationKind(rawValue: kind).map { route(of: $0, id: id, noteID: noteID) }
    }

    /// Where each of the app's own notifications opens.
    private static func route(of kind: LocalNotificationKind, id: String?, noteID: String?) -> NotificationRoute {
        switch kind {
        case .nextVisit: return id.flatMap(UUID.init(uuidString:)).map { .appointment(id: $0) } ?? .calendarToday
        case .birthday: return .followUps(.birthdays)
        case .dailySummary: return .calendarToday
        case .remindersReady: return .followUps(.reminders)
        case .recordsToWrite: return .recordsOwed
        case .checkInReminder: return checkIn(clientID: id, noteID: noteID)
        case .followUpsDue: return .followUps(.returns)
        case .messagesToSend: return .alerts
        case .patchTestCheck: return checkIn(clientID: id, noteID: nil)
        }
    }

    /// The note when the reminder names one, else the client's record; Alerts when even the client is missing.
    private static func checkIn(clientID: String?, noteID: String?) -> NotificationRoute {
        guard let client = clientID.flatMap(UUID.init(uuidString:)) else { return .alerts }
        guard let note = noteID.flatMap(UUID.init(uuidString:)) else { return .client(id: client) }
        return .incident(clientID: client, incidentID: note)
    }
}
