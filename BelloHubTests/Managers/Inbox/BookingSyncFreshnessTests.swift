//
//  BookingSyncFreshnessTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D202: the agenda reads the server when it comes on screen and while it stays there, never more than once per
/// `freshFor` for a tab switch, with no notification needed (the owner's iPhone 18 Pro Max, 2026-12-07).
@MainActor
@Suite("BookingSyncService freshness")
struct BookingSyncFreshnessTests {
    private struct Rig {
        let sync: BookingSyncService
        let repository: FakeInboxRepository
        let clock: MutableClock
        let defaults: UserDefaults
        let suite: String

        @MainActor
        func cleanUp() {
            sync.stopListening()
            defaults.removePersistentDomain(forName: suite)
        }
    }

    private static func reads(_ repository: FakeInboxRepository) async -> Int {
        await repository.reads.filter { $0 == "bookings" }.count
    }

    private func makeRig(
        sleeper: @escaping @Sendable (Duration) async throws -> Void = { try await Task.sleep(for: $0) }
    ) -> Rig {
        let suite = "test.freshness.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        let repository = FakeInboxRepository()
        let clock = MutableClock()
        let vault = VaultService(repository: InMemoryClientRecordRepository())
        let queue = OutboundQueue(
            repository: repository, defaults: defaults, now: { clock.now }, retryDelays: [.seconds(600)],
            sleeper: { try await Task.sleep(for: $0) }
        )
        let sync = BookingSyncService(
            repository: repository, queue: queue, appointments: AppointmentService(vault: vault), vault: vault,
            defaults: defaults, now: { clock.now }, pollInterval: nil, sleeper: sleeper
        )
        return Rig(sync: sync, repository: repository, clock: clock, defaults: defaults, suite: suite)
    }

    /// Started and its first read done, as when the app opens.
    private func started(_ rig: Rig) async {
        let repository = rig.repository
        rig.sync.startListening(userId: InboxRig.userID)
        #expect(await Wait.until { await Self.reads(repository) == 1 })
        #expect(await Wait.untilMain { !rig.sync.isSyncing })
    }

    @Test("Stale means no read yet, or one at least the given age")
    func staleness() {
        let now = TestClock.now
        #expect(BookingSyncService.isStale(syncedAt: nil, now: now, maxAge: .seconds(15)))
        #expect(!BookingSyncService.isStale(syncedAt: now.addingTimeInterval(-14), now: now, maxAge: .seconds(15)))
        #expect(BookingSyncService.isStale(syncedAt: now.addingTimeInterval(-15), now: now, maxAge: .seconds(15)))
    }

    @Test("Choosing the Agenda right after a read does not call the server; later it reads again")
    func tabChoiceReadsWhenStale() async {
        let rig = makeRig()
        defer { rig.cleanUp() }
        let repository = rig.repository
        await started(rig)

        rig.sync.syncIfStale()
        #expect(await Self.reads(repository) == 1, "the read of a moment ago is current")

        rig.clock.advance(by: 16)
        rig.sync.syncIfStale()
        #expect(await Wait.until { await Self.reads(repository) == 2 })
    }

    @Test("Signed out or locked, nothing is read")
    func notListeningReadsNothing() async {
        let rig = makeRig()
        defer { rig.cleanUp() }
        let repository = rig.repository

        rig.sync.syncIfStale()

        // Proves an absence: a read would have reached the fake server by now.
        try? await Task.sleep(for: .milliseconds(200))
        #expect(await Self.reads(repository) == 0)
    }

    @Test("While the agenda is on screen it reads every interval, and stops when it leaves")
    func keepsFreshWhileOnScreen() async {
        let ticks = AsyncStream.makeStream(of: Void.self)
        let rig = makeRig(sleeper: { _ in
            for await _ in ticks.stream { return }
            throw CancellationError()
        })
        defer { rig.cleanUp() }
        let repository = rig.repository
        await started(rig)
        rig.clock.advance(by: 16)

        let watching = Task { await rig.sync.keepFresh(every: .seconds(30)) }
        #expect(await Wait.until { await Self.reads(repository) == 2 }, "coming on screen reads a stale agenda at once")
        #expect(await Wait.untilMain { !rig.sync.isSyncing })

        rig.clock.advance(by: 30)
        ticks.continuation.yield()
        #expect(await Wait.until { await Self.reads(repository) == 3 }, "then once per interval")
        #expect(await Wait.untilMain { !rig.sync.isSyncing })

        watching.cancel()
        ticks.continuation.finish()
        await watching.value
        rig.clock.advance(by: 60)
        // Proves an absence: a read would have reached the fake server by now.
        try? await Task.sleep(for: .milliseconds(200))
        #expect(await Self.reads(repository) == 3, "gone from the screen, the agenda stops reading")
    }
}
