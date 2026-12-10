//
//  OfflineInboxRepository.swift
//  BelloHub
//

import Foundation

/// No server (previews, a build without one): every read is empty and every write says so honestly, so the inbox shows
/// what the phone knows and nothing pretends to have reached the server.
struct OfflineInboxRepository: InboxRepository {
    func bookings(uid: String, since: Date) async throws -> [IncomingBooking] { [] }
    func rescheduleRequests(uid: String) async throws -> [RescheduleRequest] { [] }
    func waitlist(uid: String) async throws -> [WaitlistRequest] { [] }
    func bookingAttempts(uid: String) async throws -> [BookingAttempt] { [] }
    func booking(uid: String, id: String) async throws -> IncomingBooking? { nil }
    func cancelBookingByOwner(id: String, byClient: Bool) async throws {
        throw BookingRepositoryError.notPublishedYet
    }
    func markClientConfirmed(bookingId: String) async throws { throw BookingRepositoryError.notPublishedYet }
    func moveBookingByOwner(id: String, startsAt: Date) async throws { throw BookingRepositoryError.notPublishedYet }
    func markNoShow(phone: String, markId: UUID, markedAt: Date, bookingId: String) async throws {
        throw BookingRepositoryError.notPublishedYet
    }
    func forgiveNoShow(phone: String, markId: UUID) async throws { throw BookingRepositoryError.notPublishedYet }
    func unmarkNoShow(phone: String, markId: UUID, bookingId: String) async throws {
        throw BookingRepositoryError.notPublishedYet
    }
    func restoreBookingByOwner(id: String) async throws { throw BookingRepositoryError.notPublishedYet }
    func updateBookingByOwner(_ change: BookingServiceChange) async throws {
        throw BookingRepositoryError.notPublishedYet
    }
    func closeBookingByOwner(_ close: BookingClose) async throws { throw BookingRepositoryError.notPublishedYet }
    func respondBookingRequest(id: String, approve: Bool) async throws -> BookingRequestOutcome {
        throw BookingRepositoryError.notPublishedYet
    }
    func respondRescheduleRequest(id: String, accept: Bool) async throws -> RescheduleOutcome {
        throw BookingRepositoryError.notPublishedYet
    }
    func offerWaitlistSlot(_ offer: WaitlistOffer) async throws -> WaitlistOfferOutcome {
        throw BookingRepositoryError.notPublishedYet
    }
    func suggestBookingTime(bookingId: String, startsAt: Date) async throws -> BookingSuggestionOutcome {
        throw BookingRepositoryError.notPublishedYet
    }
    func mintManageLink(bookingId: String) async throws -> ClientManageLink {
        throw BookingRepositoryError.notPublishedYet
    }
    func registerManualBooking(_ registration: ManualBookingRegistration) async throws -> ClientManageLink {
        throw BookingRepositoryError.notPublishedYet
    }
    func createFormLink(
        linkId: String, content: FormLinkContent, visit: FormLinkVisit?, asksWhatChanged: Bool
    ) async throws -> FormLinkAddress {
        throw BookingRepositoryError.notPublishedYet
    }
    func cancelFormLink(linkId: String) async throws { throw BookingRepositoryError.notPublishedYet }
    func formLinkOpenings(linkIds: [String]) async throws -> [String: Date] { [:] }
    func putConsentPages(_ pages: [ConsentPageUpload]) async throws -> [String] {
        throw BookingRepositoryError.notPublishedYet
    }
    func removeWaitlistEntry(id: String) async throws { throw BookingRepositoryError.notPublishedYet }
    func resetNoShowCount(phone: String) async throws { throw BookingRepositoryError.notPublishedYet }
    func setOnlineBookingStopped(phone: String, stopped: Bool) async throws {
        throw BookingRepositoryError.notPublishedYet
    }
    func setHoldNewClients(_ hold: Bool) async throws { throw BookingRepositoryError.notPublishedYet }
    func setNotificationPrefs(_ prefs: ServerNotificationPrefs) async throws {
        throw BookingRepositoryError.notPublishedYet
    }
    func mailboxItems(uid: String) async throws -> [MailboxItem] { [] }
    func mailboxItem(id: String) async throws -> MailboxItem { throw BookingRepositoryError.notPublishedYet }
    func acknowledgeMailboxItem(id: String) async throws { throw BookingRepositoryError.notPublishedYet }
    func deleteClientServerData(phone: String?, bookingIds: [String], formLinkIds: [String]) async throws {
        throw BookingRepositoryError.notPublishedYet
    }
    func registerDevice(fcmToken: String, locale: String?) async throws { throw BookingRepositoryError.notPublishedYet }
    func unregisterDevice(fcmToken: String) async throws { throw BookingRepositoryError.notPublishedYet }
}
