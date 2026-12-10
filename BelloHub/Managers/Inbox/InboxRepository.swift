//
//  InboxRepository.swift
//  BelloHub
//

import Foundation

/// The server side of what arrives through her link: bookings, reschedule requests, the waitlist, the sealed mailbox
/// and her devices for push (firebase/functions/API.md sections 6.3, 6.5, 6.6 and 8). Reads are the owner's direct
/// Firestore reads; writes are callable functions. Clinical data never travels through it: the mailbox items are
/// opaque envelopes until `MailboxService` opens them on the phone.
///
/// `RemoteInboxRepository` talks to the server; `OfflineInboxRepository` is the stand-in for builds without one;
/// `UITestInboxRepository` (DEBUG) is an in-memory server for UI tests. Every method throws `BookingRepositoryError`.
protocol InboxRepository: Sendable {
    /// Her bookings whose visit starts at or after `since`.
    func bookings(uid: String, since: Date) async throws -> [IncomingBooking]
    func rescheduleRequests(uid: String) async throws -> [RescheduleRequest]
    func waitlist(uid: String) async throws -> [WaitlistRequest]
    /// JOURNEY-07: clients she paused who tried to book (`bookingAttempts`, owner-read, server-written).
    func bookingAttempts(uid: String) async throws -> [BookingAttempt]
    /// One of her bookings by id, wherever its time is; nil when the server no longer has it (purged, deleted). The
    /// sync asks for a visit whose booking left the list it reads, so no visit stays stale out of sight.
    func booking(uid: String, id: String) async throws -> IncomingBooking?

    /// She cancelled a link visit in the app (`cancelBookingByOwner`): the booking becomes `cancelledByPro` and the
    /// client is told while the visit is still ahead. With `byClient` she records that the client asked (JOURNEY-02):
    /// `cancelledByClient`, late by the booking's policy, and no e-mail. `BOOKING_NOT_ACTIVE` (`rejected`) when it no
    /// longer holds time on the server.
    func cancelBookingByOwner(id: String, byClient: Bool) async throws
    /// D62-8 "She confirmed": the client said yes to her, so her page shows the visit as confirmed
    /// (`markClientConfirmed`).
    func markClientConfirmed(bookingId: String) async throws
    /// She moved a link visit in the app (`moveBookingByOwner`); the server keeps the booking's length.
    func moveBookingByOwner(id: String, startsAt: Date) async throws
    /// `markNoShow` `mark` with the booking: her count for that phone, and the booking's status becomes `noShow`.
    func markNoShow(phone: String, markId: UUID, markedAt: Date, bookingId: String) async throws
    /// `markNoShow` `forgive`: that mark no longer counts.
    func forgiveNoShow(phone: String, markId: UUID) async throws
    /// `markNoShow` `unmark` (WORK-06): she undid the no-show; the mark goes and the booking is confirmed again.
    func unmarkNoShow(phone: String, markId: UUID, bookingId: String) async throws
    /// WORK-06 (`restoreBookingByOwner`): she undid her cancel; `conflict` when the time was taken meanwhile,
    /// `rejected` when it is too late or was not her cancel.
    func restoreBookingByOwner(id: String) async throws
    /// WORK-07 (`updateBookingByOwner`): the new service of a visit the server knows; the start stays.
    func updateBookingByOwner(_ change: BookingServiceChange) async throws
    /// JOURNEY-04 (`closeBookingByOwner`): her close of a link visit (completed, not attended) or her undo of it; the
    /// server keeps only the booking's status. `rejected` when the booking no longer holds a visit there (cancelled,
    /// declined, purged), `conflict` when a reopened visit's time was taken meanwhile.
    func closeBookingByOwner(_ close: BookingClose) async throws

    func respondBookingRequest(id: String, approve: Bool) async throws -> BookingRequestOutcome
    func respondRescheduleRequest(id: String, accept: Bool) async throws -> RescheduleOutcome
    func offerWaitlistSlot(_ offer: WaitlistOffer) async throws -> WaitlistOfferOutcome
    /// "Suggest another time": declines the request and holds `startsAt` for the client (`suggestBookingTime`).
    func suggestBookingTime(bookingId: String, startsAt: Date) async throws -> BookingSuggestionOutcome
    /// The client's own link to change or cancel one booking (`mintManageLink`), for a message she sends herself. The
    /// server returns the same link for 30 minutes and refuses a booking that no longer holds time.
    func mintManageLink(bookingId: String) async throws -> ClientManageLink
    /// Registers an appointment created by hand in the app, creating or updating an active `BookingDoc` on the server
    /// and returning the client's exclusive manage link (`/m/<token>`).
    func registerManualBooking(_ registration: ManualBookingRegistration) async throws -> ClientManageLink
    /// D132: makes the individual form link `linkId` (`createFormLink`): one version of her own form (only questions
    /// and answers' words), one version of her consent (D188 G) or the health form. `visit` names the appointment it
    /// is for (its start and her time zone only). Asking again with the same id gives the same address.
    /// `asksWhatChanged` (W9, D253 option 3): a health link for a client who gave one before; the page asks what
    /// changed and never carries her earlier answers.
    func createFormLink(
        linkId: String, content: FormLinkContent, visit: FormLinkVisit?, asksWhatChanged: Bool
    ) async throws -> FormLinkAddress
    /// D229: the pages of her consent document (`putConsentPages`), each kept once by the server by its SHA-256. A
    /// page without `data` only asks; at most `ConsentPageRules.pagesPerCall` carry data. Returns the hashes the
    /// server still lacks.
    func putConsentPages(_ pages: [ConsentPageUpload]) async throws -> [String]
    /// D132: she cancelled the link (`cancelFormLink`); the page then says it no longer works. Idempotent.
    func cancelFormLink(linkId: String) async throws
    /// P6 (D230): when the client first opened each of these links (`getFormLinkOpens`), by lowercased link id. Only
    /// opened links of hers are in it; at most `FormLinkRules.openingsPerCall` ids per call.
    func formLinkOpenings(linkIds: [String]) async throws -> [String: Date]
    func removeWaitlistEntry(id: String) async throws
    /// `markNoShow` with `reset`: her count starts from zero and online booking opens again for her (2.10).
    func resetNoShowCount(phone: String) async throws
    /// The "Stop online booking" switch of one client, by phone (`setOnlineBookingStopped`): that phone sees her
    /// booking page as paused. Setting the same value again is harmless (idempotent).
    func setOnlineBookingStopped(phone: String, stopped: Bool) async throws
    /// D61 (`setHoldNewClients`): while `hold` is on, a new phone that books online waits for her approval. Her iPhone
    /// decides it (D59); setting the same value again is harmless.
    func setHoldNewClients(_ hold: Bool) async throws
    /// SET-02 (`setNotificationPrefs`): her "New bookings" and "Cancellations" switches and quiet hours, so the pushes
    /// the server sends follow them. The whole choice is replaced; the same value again is harmless.
    func setNotificationPrefs(_ prefs: ServerNotificationPrefs) async throws

    /// The sealed items waiting for her, metadata and small envelopes.
    func mailboxItems(uid: String) async throws -> [MailboxItem]
    /// The same item with its envelope, for items stored in Storage.
    func mailboxItem(id: String) async throws -> MailboxItem
    /// Deletes the item on the server; an unknown id is also fine (idempotent).
    func acknowledgeMailboxItem(id: String) async throws

    /// `deleteClientServerData` (D30): the server forgets a client she deleted on the phone: her bookings, sealed
    /// items, requests, waitlist rows, portal and contact row, and (D188) the form links her app made for the client
    /// with everything they brought. At most 200 booking ids and 200 link ids per call; idempotent.
    func deleteClientServerData(phone: String?, bookingIds: [String], formLinkIds: [String]) async throws

    func registerDevice(fcmToken: String, locale: String?) async throws
    func unregisterDevice(fcmToken: String) async throws
}

extension InboxRepository {
    /// A client's phone and bookings only, no form links.
    func deleteClientServerData(phone: String?, bookingIds: [String]) async throws {
        try await deleteClientServerData(phone: phone, bookingIds: bookingIds, formLinkIds: [])
    }
}
