//
//  InboxRig.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// A `BookingSyncService` and its `OutboundQueue` over a `FakeInboxRepository` and an in-memory vault, with isolated
/// defaults. No polling and no automatic retry (a test flushes the queue itself), so every wait is on a condition.
@MainActor
struct InboxRig {
    let sync: BookingSyncService
    let queue: OutboundQueue
    let repository: FakeInboxRepository
    let vault: VaultService
    /// The calendar writes the screens make, wired to `sync` as in the app.
    let appointments: AppointmentService
    let defaults: UserDefaults
    private let suite: String

    static let userID = "user-1"

    init(repository: FakeInboxRepository) {
        suite = "test.inbox.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite) ?? .standard
        self.repository = repository
        vault = VaultService(repository: InMemoryClientRecordRepository())
        queue = OutboundQueue(
            repository: repository, defaults: defaults, now: { TestClock.now }, retryDelays: [.seconds(600)],
            sleeper: { try await Task.sleep(for: $0) }
        )
        appointments = AppointmentService(vault: vault)
        sync = BookingSyncService(
            repository: repository, queue: queue, appointments: appointments, vault: vault,
            defaults: defaults, now: { TestClock.now }, pollInterval: nil
        )
    }

    /// Starts the session and waits for the first sync, as long as `Wait`'s default: it is a precondition, and under
    /// load the first sync took more than 3 seconds (the WaitlistViewModel and RescheduleRequestViewModel flakes of
    /// 2026-10-10), then more than the 20 seconds this wait had while other builds shared the Mac (54 sync, policy,
    /// mailbox and waitlist tests on 2026-12-06, each passing alone). A passing start returns at once.
    ///
    /// It waits for the server read itself, not only for `isLoading`: after a stop the cached snapshot clears
    /// `isLoading` at once, and the sync task has not set `isSyncing` yet, so "not loading, not syncing" was true
    /// before the sync even began. A start that never syncs is an issue here, not a confusing failure further down.
    func start() async {
        let repository = repository
        let restarts = sync.userID != Self.userID
        let readsBefore = await repository.reads.filter { $0 == "bookings" }.count
        sync.startListening(userId: Self.userID)
        var read = true
        if restarts {
            read = await Wait.until {
                await repository.reads.filter { $0 == "bookings" }.count > readsBefore
            }
        }
        let settled = await Wait.untilMain { !sync.isLoading && !sync.isSyncing }
        if !(read && settled) { Issue.record("InboxRig: the first sync did not finish") }
    }

    /// A sync whose pass reads the server as it is now. `syncAsync` returns at once while another pass runs (a sync a
    /// write's outcome started): the test then went on before the server's answer was imported. Waiting for that pass
    /// first makes this call run its own; a pass asked for during it runs before it returns.
    func syncFromServer() async {
        await Wait.untilMain { !sync.isSyncing }
        await sync.syncAsync()
    }

    /// Sends what is queued with the repository as the test set it now. `flushAsync` returns at once while another
    /// flush runs (the one `enqueue` or a sync's end started), and that one may have met the failure set before: the
    /// test then read the server before its write was sent. Waiting for it first makes this call send.
    func sendQueued() async {
        await Wait.untilMain { !queue.isFlushing }
        await queue.flushAsync()
    }

    /// The queue kept a change because the server could not be reached, and its first try has ended. `pending` alone
    /// is true at `enqueue`, while that try is still on its way and could still read a failure the test lifts next.
    @discardableResult
    func waitsOffline() async -> Bool {
        await Wait.untilMain { queue.waitingOn == .unreachable && !queue.isFlushing && !queue.pending.isEmpty }
    }

    /// Every visit in the vault mirrored from `bookingID`, whatever its time.
    func visits(bookingID: String) async -> [Appointment] {
        let all = DateInterval(start: .distantPast, end: .distantFuture)
        let visits = (try? await vault.repository?.loadAppointments(in: all)) ?? []
        return visits.filter { $0.bookingID == bookingID }
    }

    func cleanUp() {
        sync.stopListening()
        defaults.removePersistentDomain(forName: suite)
    }
}
