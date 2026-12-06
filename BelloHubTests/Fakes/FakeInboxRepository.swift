//
//  FakeInboxRepository.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// The inbox server in a test: serves bookings, reschedule requests and the waitlist from tables, changes them the way
/// the server would when she answers, records every write, and fails like the app would offline. Lives only in the
/// tests target; the app's stand-ins are `OfflineInboxRepository` and, in DEBUG, `UITestInboxRepository`.
actor FakeInboxRepository: InboxRepository {
    private(set) var bookings: [IncomingBooking]
    private(set) var requests: [RescheduleRequest]
    private(set) var waitlist: [WaitlistRequest]
    /// JOURNEY-07: the tries of paused clients the server keeps.
    private(set) var attempts: [BookingAttempt] = []
    /// Every write fails with this until set back to nil (reads keep working, like a flaky write path).
    private var writeFailure: BookingRepositoryError?
    private var approvalOutcome: BookingRequestOutcome = .confirmed
    private var rescheduleOutcome: RescheduleOutcome?
    private var offerOutcome: WaitlistOfferOutcome = .offered(
        holdKey: "hold", expiresAt: TestClock.now.addingTimeInterval(3 * 3_600)
    )
    /// Every write, as `name:argument`, in order.
    private(set) var writes: [String] = []
    private(set) var offers: [WaitlistOffer] = []
    /// What each form link published, by link id (nil for the health form), so a test can check no values left.
    private(set) var publishedForms: [String: PublicForm?] = [:]
    /// What each link published, and the visit it was sent for (D188).
    private(set) var publishedContents: [String: FormLinkContent] = [:]
    private(set) var publishedVisits: [String: FormLinkVisit?] = [:]
    /// The clock a new form link's expiry counts from, so a suite on its own fixed time gets an open link.
    private(set) var formLinkNow = TestClock.now
    /// The sealed mailbox: what `mailboxItems` lists, and the envelopes kept "in Storage" for `mailboxItem(id:)`.
    private(set) var mailbox: [MailboxItem] = []
    private var storedEnvelopes: [String: SealedEnvelope] = [:]
    /// Every read, as `name` (or `name:id`), in order.
    private(set) var reads: [String] = []
    /// Every read fails with this until set back to nil (offline).
    private var readFailure: BookingRepositoryError?
    /// `closeBookingByOwner` fails with this until set back to nil (the CL-02 stub answers TRY_AGAIN).
    private var closeFailure: BookingRepositoryError?
    /// Holds `bookings(uid:since:)` after it took its list and before it answers, so a test can act while a sync's
    /// read is in flight: the answer is the server as it was when the read began.
    private var bookingsGate: Gate?
    /// Holds every `createFormLink` answer, so a test can act while the server is being asked.
    private var formLinkGate: Gate?

    init(
        bookings: [IncomingBooking] = [], requests: [RescheduleRequest] = [], waitlist: [WaitlistRequest] = []
    ) {
        self.bookings = bookings
        self.requests = requests
        self.waitlist = waitlist
    }

    func setWriteFailure(_ error: BookingRepositoryError?) {
        writeFailure = error
    }

    func setAttempts(_ attempts: [BookingAttempt]) {
        self.attempts = attempts
    }

    /// What approving a booking request answers (`.needsSubscription` for D42).
    func setApprovalOutcome(_ outcome: BookingRequestOutcome) {
        approvalOutcome = outcome
    }

    /// What accepting a reschedule answers; nil = accepted or declined as asked.
    func setRescheduleOutcome(_ outcome: RescheduleOutcome?) {
        rescheduleOutcome = outcome
    }

    func setOfferOutcome(_ outcome: WaitlistOfferOutcome) {
        offerOutcome = outcome
    }

    func setReadFailure(_ error: BookingRepositoryError?) {
        readFailure = error
    }

    /// The server changed a booking by itself (the client acted on her manage page): replaces it, or adds it.
    func replace(_ booking: IncomingBooking) {
        if let index = bookings.firstIndex(where: { $0.id == booking.id }) {
            bookings[index] = booking
        } else {
            bookings.append(booking)
        }
    }

    /// The items the mailbox lists. An item listed without its envelope is served by `mailboxItem(id:)` with the
    /// envelope from `stored` (a large envelope kept in Storage).
    func setMailbox(_ items: [MailboxItem], stored: [String: SealedEnvelope] = [:]) {
        mailbox = items
        storedEnvelopes = stored
    }

    // MARK: - Reads

    func bookings(uid: String, since: Date) async throws -> [IncomingBooking] {
        try read("bookings")
        let listed = bookings.filter { !unlisted.contains($0.id) }
        if let bookingsGate { await bookingsGate.wait() }
        return listed
    }

    func rescheduleRequests(uid: String) async throws -> [RescheduleRequest] { requests }
    func waitlist(uid: String) async throws -> [WaitlistRequest] { waitlist }

    func bookingAttempts(uid: String) async throws -> [BookingAttempt] { attempts }

    func mailboxItems(uid: String) async throws -> [MailboxItem] {
        try read("mailboxItems")
        return mailbox
    }

    func mailboxItem(id: String) async throws -> MailboxItem {
        try read("mailboxItem:\(id)")
        guard var item = mailbox.first(where: { $0.id == id }) else { throw BookingRepositoryError.rejected }
        item.envelope = item.envelope ?? storedEnvelopes[id]
        return item
    }

    // MARK: - Writes

    func respondBookingRequest(id: String, approve: Bool) async throws -> BookingRequestOutcome {
        try write("respondBookingRequest:\(id):\(approve)")
        guard let index = bookings.firstIndex(where: { $0.id == id }) else { throw BookingRepositoryError.rejected }
        let outcome: BookingRequestOutcome = approve ? approvalOutcome : .declined
        switch outcome {
        case .confirmed:
            bookings[index].status = .confirmed
            bookings[index].pendingReason = nil
        case .declined: bookings[index].status = .declined
        case .needsSubscription: break
        }
        return outcome
    }

    func respondRescheduleRequest(id: String, accept: Bool) async throws -> RescheduleOutcome {
        try write("respondRescheduleRequest:\(id):\(accept)")
        guard let index = requests.firstIndex(where: { $0.id == id }) else { throw BookingRepositoryError.rejected }
        let outcome = accept ? (rescheduleOutcome ?? .accepted) : .declined
        switch outcome {
        case .accepted:
            requests[index].status = .accepted
            // As the server does: the booking moves to the asked time and counts the move.
            if let booking = bookings.firstIndex(where: { $0.id == requests[index].bookingId }) {
                bookings[booking].startsAt = requests[index].requestedStart
                bookings[booking].endsAt = requests[index].requestedEnd
                bookings[booking].rescheduleCount += 1
                bookings[booking].updatedAt = TestClock.now
            }
        case .declined: requests[index].status = .declined
        case .slotTaken: break
        }
        return outcome
    }

    func offerWaitlistSlot(_ offer: WaitlistOffer) async throws -> WaitlistOfferOutcome {
        try write("offerWaitlistSlot:\(offer.waitlistId)")
        offers.append(offer)
        if case .offered = offerOutcome, let index = waitlist.firstIndex(where: { $0.id == offer.waitlistId }) {
            waitlist[index].status = .offered
        }
        return offerOutcome
    }

    /// What a suggestion answers; `.suggested` declines the request like the server does.
    private var suggestionOutcome: BookingSuggestionOutcome = .suggested(
        holdKey: "held", expiresAt: TestClock.now.addingTimeInterval(3 * 3_600)
    )

    func setSuggestionOutcome(_ outcome: BookingSuggestionOutcome) {
        suggestionOutcome = outcome
    }

    func suggestBookingTime(bookingId: String, startsAt: Date) async throws -> BookingSuggestionOutcome {
        try write("suggestBookingTime:\(bookingId):\(CallableJSON.instant(startsAt))")
        guard let index = bookings.firstIndex(where: { $0.id == bookingId }) else {
            throw BookingRepositoryError.rejected
        }
        if case .suggested = suggestionOutcome { bookings[index].status = .declined }
        return suggestionOutcome
    }

    /// `https://bellohub.app/m/Link<bookingId>…`, valid a week; a write failure makes it fail like the server.
    func mintManageLink(bookingId: String) async throws -> ClientManageLink {
        try write("mintManageLink:\(bookingId)")
        let token = String(("Link" + bookingId + String(repeating: "0", count: 22)).prefix(22))
        let url = URL(string: "https://bellohub.app/m/\(token)") ?? URL(filePath: "/")
        return ClientManageLink(url: url, expiresAt: TestClock.now.addingTimeInterval(7 * 86_400))
    }

    func removeWaitlistEntry(id: String) async throws {
        try write("removeWaitlistEntry:\(id)")
        waitlist.removeAll { $0.id == id }
    }

    func resetNoShowCount(phone: String) async throws {
        try write("resetNoShowCount:\(phone)")
    }

    func setOnlineBookingStopped(phone: String, stopped: Bool) async throws {
        try write("setOnlineBookingStopped:\(phone):\(stopped)")
    }

    func setHoldNewClients(_ hold: Bool) async throws {
        try write("setHoldNewClients:\(hold)")
    }

    func setNotificationPrefs(_ prefs: ServerNotificationPrefs) async throws {
        let quiet = prefs.quietHours.map { "\($0.fromMinutes)-\($0.untilMinutes)" } ?? "none"
        try write("setNotificationPrefs:\(prefs.newBookings):\(prefs.cancellations):\(quiet)")
    }

    /// Bookings `bookings(uid:since:)` leaves out, as if they sat outside the window (still served by id).
    private var unlisted: Set<String> = []

    func setUnlisted(_ ids: Set<String>) {
        unlisted = ids
    }

    func booking(uid: String, id: String) async throws -> IncomingBooking? {
        try read("booking:\(id)")
        return bookings.first { $0.id == id }
    }

    func markClientConfirmed(bookingId: String) async throws {
        try write("markClientConfirmed:\(bookingId)")
        try changeActive(bookingId) {
            if $0.clientConfirmedAt == nil { $0.clientConfirmedAt = TestClock.now }
        }
    }

    func cancelBookingByOwner(id: String, byClient: Bool) async throws {
        try write(byClient ? "cancelBookingForClient:\(id)" : "cancelBookingByOwner:\(id)")
        try changeActive(id) {
            $0.status = byClient ? .cancelledByClient : .cancelledByPro
            $0.cancelledBy = byClient ? "client" : "professional"
            $0.cancelledAt = TestClock.now
            $0.isLateCancellation = false
        }
    }

    func moveBookingByOwner(id: String, startsAt: Date) async throws {
        try write("moveBookingByOwner:\(id):\(CallableJSON.instant(startsAt))")
        try changeActive(id) {
            $0.endsAt = startsAt.addingTimeInterval($0.endsAt.timeIntervalSince($0.startsAt))
            $0.startsAt = startsAt
            $0.clientConfirmedAt = nil
            $0.lateByMinutes = nil
        }
    }

    func markNoShow(phone: String, markId: UUID, markedAt: Date, bookingId: String) async throws {
        try write("markNoShow:mark:\(phone):\(bookingId)")
        if let index = bookings.firstIndex(where: { $0.id == bookingId && $0.status == .confirmed }) {
            bookings[index].status = .noShow
            bookings[index].updatedAt = TestClock.now
        }
    }

    func forgiveNoShow(phone: String, markId: UUID) async throws {
        try write("markNoShow:forgive:\(phone)")
    }

    func unmarkNoShow(phone: String, markId: UUID, bookingId: String) async throws {
        try write("markNoShow:unmark:\(phone):\(bookingId)")
        if let index = bookings.firstIndex(where: { $0.id == bookingId && $0.status == .noShow }) {
            bookings[index].status = .confirmed
            bookings[index].updatedAt = TestClock.now
        }
    }

    func restoreBookingByOwner(id: String) async throws {
        try write("restoreBookingByOwner:\(id)")
        guard let index = bookings.firstIndex(where: { $0.id == id }) else { throw BookingRepositoryError.rejected }
        guard bookings[index].status != .confirmed else { return }
        guard bookings[index].status == .cancelledByPro else { throw BookingRepositoryError.rejected }
        bookings[index].status = .confirmed
        bookings[index].cancelledBy = nil
        bookings[index].cancelledAt = nil
        bookings[index].updatedAt = TestClock.now
    }

    func updateBookingByOwner(_ change: BookingServiceChange) async throws {
        try write("updateBookingByOwner:\(change.bookingId):\(change.serviceName)")
        try changeActive(change.bookingId) {
            $0.serviceName = change.serviceName
            $0.durationMinutes = Int(change.endsAt.timeIntervalSince($0.startsAt) / 60)
            $0.endsAt = change.endsAt
        }
    }

    /// Like the server: a booking that no longer holds time is `BOOKING_NOT_ACTIVE` (`rejected`).
    private func changeActive(_ id: String, _ change: (inout IncomingBooking) -> Void) throws {
        guard let index = bookings.firstIndex(where: { $0.id == id }), bookings[index].status.holdsTime else {
            throw BookingRepositoryError.rejected
        }
        change(&bookings[index])
        bookings[index].updatedAt = TestClock.now
    }

    func acknowledgeMailboxItem(id: String) async throws {
        try write("acknowledgeMailboxItem:\(id)")
        mailbox.removeAll { $0.id == id }
    }

    func deleteClientServerData(phone: String?, bookingIds: [String]) async throws {
        try write("deleteClientServerData:\(phone ?? "-"):\(bookingIds.joined(separator: ","))")
        bookings.removeAll { bookingIds.contains($0.id) || $0.client.phone == phone }
    }

    func registerDevice(fcmToken: String, locale: String?) async throws {
        try write("registerDevice:\(fcmToken)")
    }

    func unregisterDevice(fcmToken: String) async throws {
        try write("unregisterDevice:\(fcmToken)")
    }

    private func read(_ call: String) throws {
        reads.append(call)
        if let readFailure { throw readFailure }
    }

    private func write(_ call: String) throws {
        if let writeFailure { throw writeFailure }
        writes.append(call)
    }
}

extension FakeInboxRepository {
    func setCloseFailure(_ error: BookingRepositoryError?) {
        closeFailure = error
    }

    /// The server's rule (API.md 6.3): a confirmed, completed or not-attended booking takes a close or its undo.
    func closeBookingByOwner(_ close: BookingClose) async throws {
        if let closeFailure { throw closeFailure }
        try write("closeBookingByOwner:\(close.bookingId):\(close.outcome.rawValue)")
        let closable: Set<IncomingBookingStatus> = [.confirmed, .completed, .noShow]
        guard let index = bookings.firstIndex(where: { $0.id == close.bookingId }),
              closable.contains(bookings[index].status) else { throw BookingRepositoryError.rejected }
        switch close.outcome {
        case .completed: bookings[index].status = .completed
        case .noShow: bookings[index].status = .noShow
        case .reopened: bookings[index].status = .confirmed
        }
        bookings[index].updatedAt = TestClock.now
    }

    func registerManualBooking(_ registration: ManualBookingRegistration) async throws -> ClientManageLink {
        try write("registerManualBooking:\(registration.appointmentId)")
        let token = String(("Link" + registration.appointmentId + String(repeating: "0", count: 22)).prefix(22))
        let url = URL(string: "https://bellohub.app/m/\(token)") ?? URL(filePath: "/")
        return ClientManageLink(url: url, expiresAt: registration.endsAt.addingTimeInterval(7 * 86_400))
    }
}

extension FakeInboxRepository {
    func setFormLinkNow(_ now: Date) {
        formLinkNow = now
    }

    /// `https://bellohub.app/f/Form<linkId>…`, valid 30 days; a write failure makes it fail like the server.
    func createFormLink(
        linkId: String, content: FormLinkContent, visit: FormLinkVisit?
    ) async throws -> FormLinkAddress {
        let target = switch content {
        case .health: "health"
        case .form(let form): "\(form.formID.uuidString.lowercased())v\(form.version)"
        case .consent(let consent): "consent\(consent.consentID.uuidString.lowercased())v\(consent.version)"
        }
        try write("createFormLink:\(linkId):\(target)")
        await formLinkGate?.wait()
        publishedForms[linkId] = content.form
        publishedContents[linkId] = content
        publishedVisits[linkId] = visit
        let token = String(("Form" + linkId.filter { $0.isLetter || $0.isNumber } + String(repeating: "0", count: 22))
            .prefix(22))
        let url = URL(string: "https://bellohub.app/f/\(token)") ?? URL(filePath: "/")
        return FormLinkAddress(url: url, expiresAt: formLinkNow.addingTimeInterval(FormLinkRules.lifetime))
    }

    func cancelFormLink(linkId: String) async throws {
        try write("cancelFormLink:\(linkId)")
    }
}

// MARK: - Holding an answer

extension FakeInboxRepository {
    func holdBookingsRead(at gate: Gate?) {
        bookingsGate = gate
    }

    func holdFormLinks(at gate: Gate?) {
        formLinkGate = gate
    }
}
