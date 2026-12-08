//
//  BookingSyncService.swift
//  BelloHub
//

import Foundation
import Observation

/// What arrives through her link, kept in step with the server: bookings go into the agenda (`BookingImporter`
/// decides how), requests wait for her answer, the waitlist is hers to offer. Read with
/// `@Environment(BookingSyncService.self)`; `startListening(userId:)` / `stopListening()` frame the signed-in,
/// unlocked session.
///
/// The server is the source of truth for every booking field (API.md section 8). The phone reads them (no live
/// listener without the SDK: it syncs on start, on a push, on foreground, on pull-to-refresh and every
/// `pollInterval`), mirrors them into the vault and answers requests through the `OutboundQueue`, so an answer given
/// offline still reaches the server. The last snapshot is cached per user so the inbox opens with what was known.
@MainActor
@Observable
final class BookingSyncService: LinkVisitChangeReporting {
    private(set) var snapshot = InboxSnapshot()
    private(set) var conflicts: [BookingConflict] = []
    /// True until the first sync finished (or the cache was loaded).
    private(set) var isLoading = true
    private(set) var isSyncing = false
    private(set) var errorMessage: String?
    /// Requests she answered that the server has not confirmed yet.
    private(set) var answering: Set<String> = []
    /// Reschedule requests whose requested time was taken before she accepted.
    private(set) var slotTaken: Set<String> = []
    /// The last write the server refused for good.
    private(set) var lastFailure: BookingRepositoryError?
    /// JOURNEY-16: reschedule requests the server would not answer because they were already closed (the visit was
    /// canceled or moved first). 2.11 says so instead of an error.
    private(set) var closedRequests: Set<String> = []
    /// S5 (docs/plans/multi-device-2026-12.md): booking and reschedule requests whose answer from this device the server
    /// refused for good. The server takes only the first answer, so this is most often a queued answer sent after her
    /// other device (or the client) closed the request; the screens read it through `RefusedAnswer`.
    private(set) var refusedAnswers: Set<String> = []
    /// Link visits whose last move the server refused (they went back to its time), for the Alerts tab. Set only by
    /// +RefusedMoves.
    var refusedMoves: [Appointment] = []
    /// Phones whose last online-booking switch or count reset the server refused for good. Set only by
    /// +OnlineBooking.
    var onlineBookingFailures: Set<String> = []
    /// Her calendar visit of each link booking, by booking id, as of the last import (Alerts opens it).
    private(set) var visitIDs: [String: UUID] = [:]

    @ObservationIgnored let repository: any InboxRepository
    @ObservationIgnored let queue: OutboundQueue
    @ObservationIgnored let appointments: AppointmentService
    @ObservationIgnored let vault: VaultService
    @ObservationIgnored let defaults: UserDefaults
    @ObservationIgnored let now: @Sendable () -> Date
    @ObservationIgnored private let pollInterval: Duration?
    /// Internal for +Freshness.
    @ObservationIgnored let sleeper: @Sendable (Duration) async throws -> Void
    @ObservationIgnored private(set) var userID: String?
    @ObservationIgnored private var pollTask: Task<Void, Never>?
    @ObservationIgnored private var syncTask: Task<Void, Never>?
    @ObservationIgnored private var observerToken: UUID?
    /// A sync was asked for while one ran (a push during the poll): one more pass follows, so the newer change is read.
    @ObservationIgnored private var needsAnotherPass = false
    /// Callers of `syncAsync` that came while a pass ran: resumed when it ends (extra pass included) or at a stop.
    @ObservationIgnored private var passWaiters: [CheckedContinuation<Void, Never>] = []
    /// Counts listening sessions, so the pass of a stopped session never ends or extends a newer one's.
    @ObservationIgnored private var syncSession = 0
    /// Her own link-visit changes, so a server read older than one of them never undoes it (+LinkVisits).
    @ObservationIgnored var ledger = LinkChangeLedger()
    /// D61: the "hold new online clients" value this session already queued (+NewClientHold).
    @ObservationIgnored var sentNewClientHold: Bool?
    /// SET-02: the notification choices this session already queued (+NotificationPrefs).
    @ObservationIgnored var sentNotificationPrefs: ServerNotificationPrefs?
    /// D61: new clients from the booking page were saved, so the registration gate reads its count again.
    @ObservationIgnored var clientsDidArrive: (@MainActor () async -> Void)?
    /// TS-04: who hears a write the server refused for good, by action id (+Waitlist). In memory only.
    @ObservationIgnored var refusalHandlers: [UUID: @MainActor (BookingRepositoryError) -> Void] = [:]

    init(
        repository: any InboxRepository,
        queue: OutboundQueue,
        appointments: AppointmentService,
        vault: VaultService,
        defaults: UserDefaults = .standard,
        now: @escaping @Sendable () -> Date = { Date() },
        pollInterval: Duration? = .seconds(90),
        sleeper: @escaping @Sendable (Duration) async throws -> Void = { try await Task.sleep(for: $0) }
    ) {
        self.repository = repository
        self.queue = queue
        self.appointments = appointments
        self.vault = vault
        self.defaults = defaults
        self.now = now
        self.pollInterval = pollInterval
        self.sleeper = sleeper
        appointments.linkChanges = self
    }

    // MARK: - Listening

    /// Loads the cached snapshot, syncs now and keeps syncing every `pollInterval`. Safe to call again.
    func startListening(userId: String) {
        guard userID != userId else { return }
        stopListening()
        userID = userId
        if let cached = Self.load(defaults, key: Self.key(userId)) {
            snapshot = cached
            isLoading = false
        }
        observerToken = queue.observe { [weak self] action, outcome in self?.didFinish(action, outcome) }
        queue.start(userID: userId)
        syncNow()
        guard let pollInterval else { return }
        pollTask = Task { [weak self, sleeper] in
            while !Task.isCancelled {
                try? await sleeper(pollInterval)
                guard !Task.isCancelled else { return }
                await self?.syncAsync()
            }
        }
    }

    /// Stops syncing and forgets what was loaded (lock, sign-out). The cache stays for the next start.
    func stopListening() {
        pollTask?.cancel()
        syncTask?.cancel()
        pollTask = nil
        syncTask = nil
        queue.stopObserving(observerToken)
        observerToken = nil
        queue.stop()
        userID = nil
        snapshot = InboxSnapshot()
        conflicts = []
        refusedMoves = []
        onlineBookingFailures = []
        visitIDs = [:]
        answering = []
        slotTaken = []
        closedRequests = []
        refusedAnswers = []
        sentNewClientHold = nil
        sentNotificationPrefs = nil
        lastFailure = nil
        errorMessage = nil
        isLoading = true
        needsAnotherPass = false
        ledger = LinkChangeLedger()
        syncSession += 1
        endPasses()
    }

    var isListening: Bool { userID != nil }

    // MARK: - Sync

    /// Fire-and-forget (a push, the app coming to the foreground). One sync at a time.
    func syncNow() {
        guard syncTask == nil else {
            needsAnotherPass = true
            return
        }
        syncTask = Task { [weak self] in
            await self?.syncAsync()
            self?.syncTask = nil
        }
    }

    /// For `.refreshable` and for "read the server's version, then mark it seen": returns once the server answered or
    /// failed, also when a pass was already running. Asked while a pass runs, it asks that call for one more pass and
    /// waits for it to end, so a change that arrived during a read is never left for the next poll, and a caller never
    /// goes on with the snapshot of a read that started before its change (D124b: her own change showed as news in
    /// Booking activity, marked seen with the old version). A stop ends the wait. `syncPass` must never await this:
    /// it would wait for itself.
    func syncAsync() async {
        guard let userID else { return }
        guard !isSyncing else {
            needsAnotherPass = true
            await withCheckedContinuation { passWaiters.append($0) }
            return
        }
        isSyncing = true
        let session = syncSession
        // After a stop, that stop already ended this session's waiters, and a newer session's pass may be running.
        defer { if session == syncSession { endPasses() } }
        repeat {
            needsAnotherPass = false
            await syncPass(userID: userID)
        } while needsAnotherPass && self.userID == userID && session == syncSession
    }

    private func endPasses() {
        isSyncing = false
        passWaiters.forEach { $0.resume() }
        passWaiters = []
    }

    private func syncPass(userID: String) async {
        let since = now().addingTimeInterval(-Self.lookBack)
        let startedAt = ledger.tick
        do {
            async let bookings = repository.bookings(uid: userID, since: since)
            async let requests = repository.rescheduleRequests(uid: userID)
            async let waiting = repository.waitlist(uid: userID)
            // Best effort (JOURNEY-07): a server without the collection yet must not stop the rest of the read.
            async let tried = try? repository.bookingAttempts(uid: userID)
            let (fetchedBookings, fetchedRequests, fetchedWaitlist) = try await (bookings, requests, waiting)
            let fetchedAttempts = await tried
            guard self.userID == userID else { return }
            snapshot.replaceBookings(with: fetchedBookings)
            snapshot.rescheduleRequests = fetchedRequests
            snapshot.waitlist = fetchedWaitlist
            if let fetchedAttempts { snapshot.attempts = fetchedAttempts }
            snapshot.dropExpiredOffers(now: now())
            snapshot.syncedAt = now()
            answering = answering.filter { id in
                fetchedBookings.contains { $0.id == id && $0.isPendingRequest }
                    || fetchedRequests.contains { $0.id == id && $0.isPending }
            }
            errorMessage = nil
            persist()
            await importIntoAgenda(fetchedBookings, userID: userID, readStartedAt: startedAt)
            queue.flush()
        } catch {
            errorMessage = Self.text(for: error)
        }
        isLoading = false
    }

    /// Mirrors the server's bookings into the vault: new clients, new visits, changed visits (`BookingImporter`).
    ///
    /// The visits are found by their booking, never by the bookings' times: a booking the client moved and then
    /// cancelled on the web sits at its new time, and its visit at the old one (the bug of fix-booking-status). A
    /// visit whose booking is not in the list at all (it moved before the window, or a page was cut) is looked up by
    /// id, so no visit stays stale out of sight. Bookings she changed here that the server has not taken yet, or whose
    /// answer came after this read started, are left alone: this read is older than her change.
    private func importIntoAgenda(_ bookings: [IncomingBooking], userID: String, readStartedAt: Int) async {
        guard let repository = vault.repository else {
            conflicts = []
            return
        }
        do {
            let linked = try await repository.linkedAppointments()
            let all = await bookings + lookUpMissing(linked: linked, listed: bookings, userID: userID)
            guard !all.isEmpty else {
                conflicts = []
                return
            }
            let start = (all.map(\.startsAt).min() ?? now()).addingTimeInterval(-86_400)
            let end = (all.map(\.endsAt).max() ?? now()).addingTimeInterval(86_400)
            // The window still matters for the visits she booked by hand: a conflict is an overlap with one of them.
            let nearby = try await repository.loadAppointments(in: DateInterval(start: start, end: max(end, start)))
            let clients = try await repository.allClients()
            let services = try await repository.services()
            let plan = BookingImporter.plan(
                bookings: all, appointments: linked + nearby, clients: clients, services: services, now: now(),
                heldLocally: heldLocally(since: readStartedAt)
            )
            // A new phone from the booking page becomes her client here; the vault ledger counts her (D42).
            for client in plan.newClients { try await repository.save(client) }
            if !plan.newClients.isEmpty { await clientsDidArrive?() }
            try await savePackagePlans(plan.sessionPlans, in: repository)
            for visit in plan.appointments { try await appointments.book(visit) }
            for id in plan.removals { try await repository.deleteAppointment(id: id) }
            conflicts = plan.conflicts
            visitIDs = Dictionary(
                (linked + plan.appointments).compactMap { visit in visit.bookingID.map { ($0, visit.id) } },
                uniquingKeysWith: { _, newer in newer }
            )
            await refreshRefusedMoves()
        } catch {
            errorMessage = Self.text(for: error)
        }
    }

    // MARK: - Answers

    /// Approves or declines a booking request (2.10). Decided now, sent when the server answers.
    func respond(toBooking bookingID: String, approve: Bool) {
        answering.insert(bookingID)
        refusedAnswers.remove(bookingID)
        lastFailure = nil
        queue.enqueue(.respondBookingRequest(bookingId: bookingID, approve: approve))
    }

    /// Accepts or declines a reschedule request (2.11).
    func respond(toReschedule requestID: String, accept: Bool) {
        answering.insert(requestID)
        slotTaken.remove(requestID)
        refusedAnswers.remove(requestID)
        lastFailure = nil
        queue.enqueue(.respondRescheduleRequest(requestId: requestID, accept: accept))
    }

    /// The one way the extensions change the snapshot (`+Offers`): the change is kept in the per-user cache at once.
    func changeSnapshot(_ change: (inout InboxSnapshot) -> Void) {
        change(&snapshot)
        persist()
    }

}

// MARK: - Outcomes

extension BookingSyncService {
    private func didFinish(_ action: OutboundAction, _ outcome: OutboundOutcome) {
        if let refused = refusalHandlers.removeValue(forKey: action.id), case .failed(let failure) = outcome {
            refused(failure)
            syncNow()
            return
        }
        switch (action.kind, outcome) {
        case (.respondBookingRequest(let id, _), .bookingRequest(let answer)):
            answering.remove(id)
            didAnswer(booking: id, answer)
        case (.respondRescheduleRequest(let id, _), .reschedule(let answer)):
            answering.remove(id)
            didAnswer(request: id, answer)
        case (.respondBookingRequest(let id, _), .failed(let failure)),
             (.respondRescheduleRequest(let id, _), .failed(let failure)):
            answering.remove(id)
            didFailAnswer(action.kind, failure: failure)
        case (.setOnlineBookingStopped(let phone, _), .failed(let failure)),
             (.resetNoShowCount(let phone), .failed(let failure)):
            didFailOnlineBooking(phone: phone, failure: failure)
        case (.setHoldNewClients, .failed), (.setNotificationPrefs, .failed):
            didFailAccountSetting(action.kind)
        case (.moveBookingByOwner(let bookingID, let startsAt), .failed(let failure)):
            didRefuseMove(bookingID: bookingID, attemptedStart: startsAt, failure: failure)
        case (let kind, _) where kind.changedBookingID != nil:
            // Taken, or refused for good (the booking had already changed there, BOOKING_NOT_ACTIVE): either way the
            // server now holds the truth, and the visit shows it after this sync. A refusal is not `lastFailure`: that
            // one is the request screens' error line, and this was no answer to a request.
            guard let bookingID = kind.changedBookingID else { return }
            ledger.noteChange(of: bookingID)
            // Her own change is no news for her: once the server's version is read it leaves "Booking activity".
            Task {
                await syncAsync()
                markSeen(bookingID: bookingID)
            }
        // TS-04: no other refusal is the request screens' error line (it used to show there as if her answer failed);
        // the screen that queued it hears it through `refusalHandlers`.
        default:
            break
        }
    }

    /// BOOKING_NOT_ACTIVE: the request was closed on the server first. A reschedule whose visit changed says so on
    /// 2.11 (JOURNEY-16); one answered first, on her other device or by the client, shows the server's answer after the
    /// sync below, and the screen says where it came from (S5, `RefusedAnswer`). Not `lastFailure`: the old
    /// "could not be read" line was wrong for an answer that simply came second.
    private func didFailAnswer(_ kind: OutboundAction.Kind, failure: BookingRepositoryError) {
        guard failure == .rejected else {
            lastFailure = failure
            return
        }
        switch kind {
        case .respondRescheduleRequest(let id, _):
            refusedAnswers.insert(id)
            closedRequests.insert(id)
            update(request: id) { $0.status = .cancelled }
        case .respondBookingRequest(let id, _):
            refusedAnswers.insert(id)
        default:
            break
        }
        syncNow()
    }

    private func didAnswer(booking id: String, _ answer: BookingRequestOutcome) {
        switch answer {
        case .confirmed:
            update(booking: id) {
                $0.status = .confirmed
                $0.pendingReason = nil
            }
        case .declined: update(booking: id) { $0.status = .declined }
        // Only an older server answers this (D61): the request stays open, as the sync below shows.
        case .needsSubscription: break
        }
        syncNow()
    }

    private func didAnswer(request id: String, _ answer: RescheduleOutcome) {
        switch answer {
        case .accepted:
            update(request: id) { $0.status = .accepted }
            // Her own Accept is no news for her (JOURNEY-19): once the moved booking is read it leaves "Booking
            // activity", as her other changes do.
            if let bookingID = snapshot.rescheduleRequests.first(where: { $0.id == id })?.bookingId {
                Task {
                    await syncAsync()
                    markSeen(bookingID: bookingID)
                }
                return
            }
        case .declined: update(request: id) { $0.status = .declined }
        case .slotTaken: slotTaken.insert(id)
        }
        syncNow()
    }

    private func update(booking id: String, _ change: (inout IncomingBooking) -> Void) {
        guard let index = snapshot.bookings.firstIndex(where: { $0.id == id }) else { return }
        change(&snapshot.bookings[index])
        snapshot.bookings[index].updatedAt = now()
        persist()
    }

    private func update(request id: String, _ change: (inout RescheduleRequest) -> Void) {
        guard let index = snapshot.rescheduleRequests.firstIndex(where: { $0.id == id }) else { return }
        change(&snapshot.rescheduleRequests[index])
        persist()
    }
}
