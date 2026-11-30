//
//  UITestInboxRepository.swift
//  BelloHub
//

#if DEBUG
import CryptoKit
import Foundation
import UIKit

/// An in-memory inbox server for UI tests (`-uiInbox fixtures`): the data of `UITestInboxFixtures` plus one sealed
/// health form for Helena, sealed at first read to the test key (`InMemoryKeyStore` seed), so the whole
/// open-and-import path runs on the simulator. Answers change the data like the server would. DEBUG only.
///
/// `-uiInbox newClientHeld` adds Lara's request, held by the server because her iPhone said the free registrations are
/// used (D61: `freeRegistrationsUsed`, a phone she does not have yet). `-uiInbox unverified` makes Ana's request
/// one made without the e-mail code ("Confirm on WhatsApp", verify-fallback). `-uiInbox linkVisit` serves only Bianca's
/// confirmed booking; `-uiInbox clientOnTheWeb` also moves and then cancels it on the server each time the app leaves
/// the foreground, as the client did on her manage page while the owner was away (fix-booking-status).
/// `-uiInbox homeVisit` serves only Bianca's booking, as a home visit (D116).
/// `-uiInbox refusesMove` serves Bianca's booking and refuses every move of it as a time already taken
/// (CALENDAR-APPOINTMENTS-07). `-uiInbox mailbox` adds a check-in, a deletion request and an unmatched form
/// (flow-mailbox); `-uiInbox mailboxRefusesDeletion` is the same, and refuses the first client-data deletion for good
/// (D74: the card offers Try again, and the second one goes through).
///
/// An actor, not a @MainActor class: `InboxRepository` is Sendable and the services call it from nonisolated tasks.
actor UITestInboxRepository: InboxRepository {
    enum Scenario: String {
        case fixtures
        case newClientHeld
        case unverified
        case linkVisit
        case clientOnTheWeb
        case refusesMove
        /// Only Bianca's booking, a home visit (D116).
        case homeVisit
        /// `fixtures` plus what clients sent (flow-mailbox): Helena's check-in reporting a reaction, Camila's request
        /// to delete her data and a health form no booking on the phone matches.
        case mailbox
        /// `mailbox`, with the first `deleteClientServerData` refused for good (D74).
        case mailboxRefusesDeletion

        /// Only Bianca's booking: Home's next visit is hers, nothing else arrives.
        var isLinkVisitOnly: Bool { [.linkVisit, .clientOnTheWeb, .refusesMove, .homeVisit].contains(self) }
        /// What clients sent (flow-mailbox) is served.
        var servesMailbox: Bool { [.mailbox, .mailboxRefusesDeletion].contains(self) }
    }

    private let scenario: Scenario
    private let publicKey: @Sendable @MainActor () throws -> InboxPublicKey
    private let now: Date
    private var bookings: [IncomingBooking]
    private var requests: [RescheduleRequest]
    private var waitlist: [WaitlistRequest]
    private var items: [MailboxItem] = []
    private var sealed = false
    /// `mailboxRefusesDeletion`: the first deletion was refused, so the next ones go through.
    private var refusedDeletion = false
    private(set) var acknowledged: [String] = []
    private(set) var devices: [String] = []
    /// What the app last sent with `setHoldNewClients` (D61).
    private(set) var holdsNewClients: Bool?
    /// What the app last sent with `setNotificationPrefs` (SET-02).
    private(set) var notificationPrefs: ServerNotificationPrefs?

    init(
        scenario: Scenario, publicKey: @escaping @Sendable @MainActor () throws -> InboxPublicKey,
        now: Date = Date()
    ) {
        self.scenario = scenario
        self.publicKey = publicKey
        self.now = now
        if scenario.isLinkVisitOnly {
            var visit = UITestInboxFixtures.linkVisit(now: now)
            visit.atClientHome = scenario == .homeVisit
            bookings = [visit]
            requests = []
            waitlist = []
        } else {
            bookings = UITestInboxFixtures.bookings(now: now, unverified: scenario == .unverified)
            if scenario == .newClientHeld { bookings.append(UITestInboxFixtures.heldNewClient(now: now)) }
            requests = UITestInboxFixtures.requests(now: now)
            waitlist = UITestInboxFixtures.waitlist(now: now)
        }
    }

    /// `clientOnTheWeb`: whenever the app leaves the foreground, the client moves Bianca's booking and cancels it.
    nonisolated func actOnTheWebWhenTheAppLeaves() {
        guard scenario == .clientOnTheWeb else { return }
        NotificationCenter.default.addObserver(
            forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: nil
        ) { [weak self] _ in
            Task { await self?.clientMovesThenCancels() }
        }
    }

    private func clientMovesThenCancels() {
        guard let index = bookings.firstIndex(where: {
            $0.id == UITestInboxFixtures.linkVisitBookingID && $0.status == .confirmed
        }) else { return }
        bookings[index] = UITestInboxFixtures.movedThenCancelledOnTheWeb(bookings[index], now: Date())
    }

    // MARK: - Reads

    func bookings(uid: String, since: Date) async throws -> [IncomingBooking] {
        bookings.filter { $0.startsAt >= since }
    }

    func rescheduleRequests(uid: String) async throws -> [RescheduleRequest] { requests }

    func waitlist(uid: String) async throws -> [WaitlistRequest] { waitlist }

    func bookingAttempts(uid: String) async throws -> [BookingAttempt] { [] }

    func booking(uid: String, id: String) async throws -> IncomingBooking? {
        bookings.first { $0.id == id }
    }

    func mailboxItems(uid: String) async throws -> [MailboxItem] {
        if !sealed, !scenario.isLinkVisitOnly {
            sealed = true
            if let published = try? await publicKey(), let raw = Data(base64URL: published.pub),
               let key = try? Curve25519.KeyAgreement.PublicKey(rawRepresentation: raw) {
                let form = UITestInboxFixtures.SealedFixture(
                    id: UITestInboxFixtures.intakeItemID, kind: .intake, bookingID: UITestInboxFixtures.helenaBookingID,
                    minutesAgo: 10, plaintext: UITestInboxFixtures.intakePlaintext(now: now)
                )
                seal(form, to: key)
                if scenario.servesMailbox {
                    for item in UITestInboxFixtures.mailboxItems(now: now) { seal(item, to: key) }
                }
            }
        }
        return items
    }

    private func seal(_ fixture: UITestInboxFixtures.SealedFixture, to key: Curve25519.KeyAgreement.PublicKey) {
        guard let envelope = try? EnvelopeOpener.seal(
            fixture.plaintext, to: key, kind: fixture.kind, itemId: fixture.id
        ) else { return }
        items.append(MailboxItem(
            id: fixture.id, kind: fixture.kind, bookingId: fixture.bookingID, keyId: envelope.keyId,
            sizeBytes: fixture.plaintext.count, createdAt: now.addingTimeInterval(-fixture.minutesAgo * 60),
            envelope: envelope
        ))
    }

    func mailboxItem(id: String) async throws -> MailboxItem {
        guard let item = items.first(where: { $0.id == id }) else { throw BookingRepositoryError.rejected }
        return item
    }

    // MARK: - Writes

    func respondBookingRequest(id: String, approve: Bool) async throws -> BookingRequestOutcome {
        guard let index = bookings.firstIndex(where: { $0.id == id }) else { throw BookingRepositoryError.rejected }
        bookings[index].status = approve ? .confirmed : .declined
        bookings[index].pendingReason = nil
        bookings[index].updatedAt = Date()
        return approve ? .confirmed : .declined
    }

    func respondRescheduleRequest(id: String, accept: Bool) async throws -> RescheduleOutcome {
        guard let index = requests.firstIndex(where: { $0.id == id }) else { throw BookingRepositoryError.rejected }
        requests[index].status = accept ? .accepted : .declined
        if accept, let booking = bookings.firstIndex(where: { $0.id == requests[index].bookingId }) {
            bookings[booking].startsAt = requests[index].requestedStart
            bookings[booking].endsAt = requests[index].requestedEnd
            bookings[booking].rescheduleCount += 1
            bookings[booking].updatedAt = Date()
        }
        return accept ? .accepted : .declined
    }

    func offerWaitlistSlot(_ offer: WaitlistOffer) async throws -> WaitlistOfferOutcome {
        guard let index = waitlist.firstIndex(where: { $0.id == offer.waitlistId }) else {
            throw BookingRepositoryError.rejected
        }
        waitlist[index].status = .offered
        waitlist[index].offeredAt = Date()
        return .offered(holdKey: "offer-\(offer.waitlistId)", expiresAt: Date().addingTimeInterval(3 * 3_600))
    }

    func suggestBookingTime(bookingId: String, startsAt: Date) async throws -> BookingSuggestionOutcome {
        guard let index = bookings.firstIndex(where: { $0.id == bookingId }) else {
            throw BookingRepositoryError.rejected
        }
        bookings[index].status = .declined
        return .suggested(holdKey: "suggest-\(bookingId)", expiresAt: Date().addingTimeInterval(3 * 3_600))
    }

    /// A fixed 22-character token per form link, so a UI test can find the exact link in the message (D132).
    func createFormLink(linkId: String, form: PublicForm?) async throws -> FormLinkAddress {
        let letters = linkId.filter { $0.isLetter || $0.isNumber }
        let token = String(("Form" + letters + String(repeating: "x", count: 22)).prefix(22))
        let url = BookingLink.defaultBaseURL.appending(path: "f").appending(path: token)
        return FormLinkAddress(url: url, expiresAt: Date().addingTimeInterval(FormLinkRules.lifetime))
    }

    func cancelFormLink(linkId: String) async throws {}

    /// A fixed 22-character token per booking, so a UI test can find the exact link in the message.
    func mintManageLink(bookingId: String) async throws -> ClientManageLink {
        guard let booking = bookings.first(where: { $0.id == bookingId }), booking.status.holdsTime else {
            throw BookingRepositoryError.rejected
        }
        let letters = bookingId.filter { $0.isLetter || $0.isNumber }
        let token = String(("UITest" + letters + String(repeating: "x", count: 22)).prefix(22))
        let url = BookingLink.defaultBaseURL.appending(path: "m").appending(path: token)
        return ClientManageLink(url: url, expiresAt: booking.endsAt.addingTimeInterval(7 * 86_400))
    }

    func registerManualBooking(_ registration: ManualBookingRegistration) async throws -> ClientManageLink {
        let letters = registration.appointmentId.filter { $0.isLetter || $0.isNumber }
        let token = String(("UITest" + letters + String(repeating: "x", count: 22)).prefix(22))
        let url = BookingLink.defaultBaseURL.appending(path: "m").appending(path: token)
        return ClientManageLink(url: url, expiresAt: registration.endsAt.addingTimeInterval(7 * 86_400))
    }

    func removeWaitlistEntry(id: String) async throws {
        waitlist.removeAll { $0.id == id }
    }

    func resetNoShowCount(phone: String) async throws {}

    func setOnlineBookingStopped(phone: String, stopped: Bool) async throws {}

    func setHoldNewClients(_ hold: Bool) async throws {
        holdsNewClients = hold
    }

    func setNotificationPrefs(_ prefs: ServerNotificationPrefs) async throws {
        notificationPrefs = prefs
    }

    func markClientConfirmed(bookingId: String) async throws {
        try change(bookingId) {
            if $0.clientConfirmedAt == nil { $0.clientConfirmedAt = Date() }
        }
    }

    func cancelBookingByOwner(id: String, byClient: Bool) async throws {
        try change(id) {
            $0.status = byClient ? .cancelledByClient : .cancelledByPro
            $0.cancelledBy = byClient ? "client" : "professional"
            $0.cancelledAt = Date()
            $0.isLateCancellation = false
        }
    }

    func moveBookingByOwner(id: String, startsAt: Date) async throws {
        if scenario == .refusesMove { throw BookingRepositoryError.conflict }
        try change(id) {
            $0.endsAt = startsAt.addingTimeInterval($0.endsAt.timeIntervalSince($0.startsAt))
            $0.startsAt = startsAt
            $0.clientConfirmedAt = nil
            $0.lateByMinutes = nil
        }
    }

    func markNoShow(phone: String, markId: UUID, markedAt: Date, bookingId: String) async throws {
        // The server counts the mark either way and changes only a booking still confirmed.
        guard let index = bookings.firstIndex(where: { $0.id == bookingId && $0.status == .confirmed }) else { return }
        bookings[index].status = .noShow
        bookings[index].updatedAt = Date()
    }

    func forgiveNoShow(phone: String, markId: UUID) async throws {}

    func unmarkNoShow(phone: String, markId: UUID, bookingId: String) async throws {
        guard let index = bookings.firstIndex(where: { $0.id == bookingId && $0.status == .noShow }) else { return }
        bookings[index].status = .confirmed
        bookings[index].updatedAt = Date()
    }

    /// The server's rule (API.md 6.3): a confirmed, completed or not-attended booking takes a close or its undo.
    func closeBookingByOwner(_ close: BookingClose) async throws {
        let closable: Set<IncomingBookingStatus> = [.confirmed, .completed, .noShow]
        guard let index = bookings.firstIndex(where: { $0.id == close.bookingId }),
              closable.contains(bookings[index].status) else { throw BookingRepositoryError.rejected }
        switch close.outcome {
        case .completed: bookings[index].status = .completed
        case .noShow: bookings[index].status = .noShow
        case .reopened: bookings[index].status = .confirmed
        }
        bookings[index].updatedAt = Date()
    }

    func restoreBookingByOwner(id: String) async throws {
        guard let index = bookings.firstIndex(where: { $0.id == id }) else { throw BookingRepositoryError.rejected }
        guard bookings[index].status != .confirmed else { return }
        guard bookings[index].status == .cancelledByPro else { throw BookingRepositoryError.rejected }
        bookings[index].status = .confirmed
        bookings[index].cancelledBy = nil
        bookings[index].cancelledAt = nil
        bookings[index].updatedAt = Date()
    }

    func updateBookingByOwner(_ change: BookingServiceChange) async throws {
        try self.change(change.bookingId) {
            $0.serviceName = change.serviceName
            $0.serviceId = change.serviceId ?? $0.serviceId
            $0.durationMinutes = Int(change.endsAt.timeIntervalSince($0.startsAt) / 60)
            $0.endsAt = change.endsAt
        }
    }

    /// Like the server: only a booking that still holds time changes (`BOOKING_NOT_ACTIVE` otherwise).
    private func change(_ id: String, _ update: (inout IncomingBooking) -> Void) throws {
        guard let index = bookings.firstIndex(where: { $0.id == id }), bookings[index].status.holdsTime else {
            throw BookingRepositoryError.rejected
        }
        update(&bookings[index])
        bookings[index].updatedAt = Date()
    }

    func deleteClientServerData(phone: String?, bookingIds: [String]) async throws {
        if scenario == .mailboxRefusesDeletion, !refusedDeletion {
            refusedDeletion = true
            throw BookingRepositoryError.rejected
        }
        bookings.removeAll { booking in bookingIds.contains(booking.id) || booking.client.phone == phone }
    }

    func acknowledgeMailboxItem(id: String) async throws {
        acknowledged.append(id)
        items.removeAll { $0.id == id }
    }

    func registerDevice(fcmToken: String, locale: String?) async throws {
        devices.append(fcmToken)
    }

    func unregisterDevice(fcmToken: String) async throws {
        devices.removeAll { $0 == fcmToken }
    }
}
#endif
