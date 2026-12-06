//
//  OutboundAction.swift
//  BelloHub
//

import Foundation

/// A write to the server that was decided on the phone and must reach it even if the network is away now
/// (docs/04-ARCHITECTURE.md section 3, "offline first"). The `id` is the idempotent key: the same action is never
/// sent twice as two different things, and replaying it after a crash is safe (every target function tolerates a
/// repeat: a second acknowledge is `ok`, a second answer to a request is refused as already answered and dropped).
struct OutboundAction: Identifiable, Hashable, Codable, Sendable {
    enum Kind: Hashable, Codable, Sendable {
        case respondBookingRequest(bookingId: String, approve: Bool)
        case respondRescheduleRequest(requestId: String, accept: Bool)
        case acknowledgeMailboxItem(itemId: String)
        case removeWaitlistEntry(waitlistId: String)
        case resetNoShowCount(phone: String)
        /// Her "Stop online booking" switch for one client, or "Allow online booking again" (`stopped` false). Setting
        /// the same value twice is harmless, so a replay after a crash is safe.
        case setOnlineBookingStopped(phone: String, stopped: Bool)
        /// D61: whether new clients who book online wait for her (her free registrations are used and she has no plan,
        /// as this iPhone decides it). The same value twice is harmless; actions on the account go out in order, so
        /// the last one she decided is the one the server keeps.
        case setHoldNewClients(hold: Bool)
        /// SET-02: her notification choices for the server's pushes. The last one she made is the one kept; a replay is
        /// harmless.
        case setNotificationPrefs(ServerNotificationPrefs)
        case registerDevice(fcmToken: String, locale: String?)
        case unregisterDevice(fcmToken: String)
        /// She deleted a client on the phone: the server forgets her too (D30). At most 200 booking ids per action.
        case deleteClientServerData(phone: String?, bookingIds: [String])
        /// Clients registered while the server was away (D42). Since D59 nothing enqueues it and the server no longer
        /// counts for the app; it stays only so a queue saved by an older version still reads, and is dropped unsent.
        case reserveRegistrations(claims: [RegistrationClaim])
        /// Only an opaque local id is persisted; contact details are read from the vault when retried.
        case registerManualBooking(appointmentID: UUID, timeZoneID: String, locale: String?)
        /// She cancelled a link visit in the app (`cancelBookingByOwner`).
        case cancelBookingByOwner(bookingId: String)
        /// JOURNEY-02: she recorded that the client asked to cancel (`cancelBookingByOwner` `by: "client"`). A case of
        /// its own, so a queue saved by an older version still reads.
        case cancelBookingForClient(bookingId: String)
        /// She moved a link visit in the app (`moveBookingByOwner`).
        case moveBookingByOwner(bookingId: String, startsAt: Date)
        /// She marked a link visit as a no-show (`markNoShow` `mark` with the booking: its status becomes `noShow`).
        case markNoShow(bookingId: String, phone: String, markId: UUID, markedAt: Date)
        /// She forgave that no-show (`markNoShow` `forgive`): it no longer counts against the client.
        case forgiveNoShow(bookingId: String, phone: String, markId: UUID)
        /// D62-8: she marked that the client confirmed ("She confirmed") on a link visit (`markClientConfirmed`).
        case markClientConfirmed(bookingId: String)
        /// WORK-06: she undid that no-show (`markNoShow` `unmark`): the mark goes and the booking is confirmed again.
        case unmarkNoShow(bookingId: String, phone: String, markId: UUID)
        /// WORK-06: she undid her cancel of a link visit (`restoreBookingByOwner`).
        case restoreBookingByOwner(bookingId: String)
        /// WORK-07: she changed the service of a link visit (`updateBookingByOwner`). Her catalog only.
        case updateBookingByOwner(BookingServiceChange)
        /// JOURNEY-04: her close of a link visit (completed, not attended) or her undo of it (`closeBookingByOwner`).
        /// A case of its own, so a queue saved by an older version still reads.
        case closeBookingByOwner(BookingClose)
        /// D132: she cancelled an individual form link, or deleted the client it was for (`cancelFormLink`). A repeat
        /// is harmless (an absent link is ok).
        case cancelFormLink(linkId: String)
        /// D188 (forms-link-contract 7.5): she deleted the client the links were for; the server deletes them with
        /// every photo, file and answer they brought (`deleteClientServerData` `formLinkIds`, at most 200). A case of
        /// its own, so a queue saved by an older version still reads. A repeat is harmless.
        case deleteClientFormLinks(linkIds: [String])

        /// The link booking whose state this action changes on the server. Until the server took it, a sync must not
        /// put the server's older state back over her change (`BookingImporter`).
        var changedBookingID: String? {
            switch self {
            case .cancelBookingByOwner(let id), .cancelBookingForClient(let id), .moveBookingByOwner(let id, _),
                 .markNoShow(let id, _, _, _), .forgiveNoShow(let id, _, _), .markClientConfirmed(let id),
                 .unmarkNoShow(let id, _, _), .restoreBookingByOwner(let id):
                id
            case .updateBookingByOwner(let change):
                change.bookingId
            case .closeBookingByOwner(let close):
                close.bookingId
            default:
                nil
            }
        }
    }

    let id: UUID
    let kind: Kind
    let createdAt: Date
    var attempts: Int

    init(id: UUID = UUID(), kind: Kind, createdAt: Date, attempts: Int = 0) {
        self.id = id
        self.kind = kind
        self.createdAt = createdAt
        self.attempts = attempts
    }

    /// Actions on the same thing are sent in order; unrelated ones may be reordered after a failure.
    var aggregate: String {
        switch kind {
        case .respondBookingRequest(let bookingId, _), .cancelBookingByOwner(let bookingId),
             .cancelBookingForClient(let bookingId),
             .moveBookingByOwner(let bookingId, _), .markNoShow(let bookingId, _, _, _),
             .forgiveNoShow(let bookingId, _, _), .markClientConfirmed(let bookingId),
             .unmarkNoShow(let bookingId, _, _), .restoreBookingByOwner(let bookingId):
            "booking:\(bookingId)"
        case .updateBookingByOwner(let change): "booking:\(change.bookingId)"
        case .closeBookingByOwner(let close): "booking:\(close.bookingId)"
        case .respondRescheduleRequest(let requestId, _): "reschedule:\(requestId)"
        case .acknowledgeMailboxItem(let itemId): "mailbox:\(itemId)"
        case .removeWaitlistEntry(let waitlistId): "waitlist:\(waitlistId)"
        case .resetNoShowCount(let phone), .setOnlineBookingStopped(let phone, _): "contact:\(phone)"
        case .registerDevice, .unregisterDevice: "device"
        case .setHoldNewClients: "account:holdNewClients"
        case .setNotificationPrefs: "account:notificationPrefs"
        case .deleteClientServerData(let phone, let bookingIds): "contact:\(phone ?? bookingIds.first ?? "")"
        case .reserveRegistrations: "registrations"
        case .registerManualBooking(let id, _, _): "booking:\(id.uuidString.lowercased())"
        case .cancelFormLink(let linkId): "formLink:\(linkId)"
        case .deleteClientFormLinks(let linkIds): "formLinks:\(linkIds.first ?? "")"
        }
    }
}
