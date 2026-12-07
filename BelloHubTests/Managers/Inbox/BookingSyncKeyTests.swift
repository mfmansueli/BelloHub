//
//  BookingSyncKeyTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CryptoKit
import Foundation
import Testing

/// The owner's iPhone 18 Pro Max, 2026-12-07: a client booked on the page and moved the visit, the server held the new
/// time and the inbox had it, but the agenda and the Clients list never showed it. The booking import reads her
/// clients first (to match the phone), and with a key that opened none of them that read failed, so nothing was filed.
/// These run the real store and cipher with two keys, as on her iPhones.
@MainActor
@Suite("BookingSyncService with a key that opens none of her clients")
struct BookingSyncKeyTests {
    private struct Rig {
        let sync: BookingSyncService
        let here: SwiftDataClientRecordRepository
        let policy: VaultReadPolicy
        let defaults: UserDefaults
        let suite: String

        func visits(bookingID: String) async throws -> [Appointment] {
            let all = DateInterval(start: .distantPast, end: .distantFuture)
            return try await here.loadAppointments(in: all).filter { $0.bookingID == bookingID }
        }

        @MainActor
        func cleanUp() {
            sync.stopListening()
            defaults.removePersistentDomain(forName: suite)
        }
    }

    private static func codecWithNewKey() -> VaultFieldCodec {
        VaultFieldCodec(keys: FixedKeyProvider(key: SymmetricKey(size: .bits256)))
    }

    private func makeRig(bookings: [IncomingBooking]) async throws -> Rig {
        let container = try VaultContainerFactory.make(storage: .inMemory)
        let elsewhere = SwiftDataClientRecordRepository(
            modelContainer: container, codec: Self.codecWithNewKey(),
            clock: { TestClock.now }, zoneEraser: FakeZoneEraser()
        )
        try await elsewhere.save(Client(name: "Ana", phoneE164: "+5511900000001", createdAt: TestClock.now))
        let policy = VaultReadPolicy()
        let here = SwiftDataClientRecordRepository(
            modelContainer: container, codec: Self.codecWithNewKey(),
            clock: { TestClock.now }, zoneEraser: FakeZoneEraser(), readPolicy: policy
        )
        let vault = VaultService(repository: here)
        let suite = "test.bookingkey.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        let server = FakeInboxRepository(bookings: bookings)
        let queue = OutboundQueue(
            repository: server, defaults: defaults, now: { TestClock.now }, retryDelays: [.seconds(600)],
            sleeper: { try await Task.sleep(for: $0) }
        )
        let sync = BookingSyncService(
            repository: server, queue: queue, appointments: AppointmentService(vault: vault), vault: vault,
            defaults: defaults, now: { TestClock.now }, pollInterval: nil
        )
        return Rig(sync: sync, here: here, policy: policy, defaults: defaults, suite: suite)
    }

    @Test("With a key that opens none of her clients the booking is in the inbox but never reaches the agenda")
    func bookingNeverFiled() async throws {
        let booking = makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: 2)
        let rig = try await makeRig(bookings: [booking])
        defer { rig.cleanUp() }

        rig.sync.startListening(userId: "user-1")
        await rig.sync.syncAsync()

        #expect(rig.sync.snapshot.bookings.map(\.id) == ["bk-1"], "the server's booking is read")
        #expect(try await rig.visits(bookingID: "bk-1").isEmpty, "the cause: filing stopped at her clients")
        #expect(rig.sync.errorMessage != nil)
    }

    @Test("Once she goes on with this key (D201), the booking is filed at its time")
    func bookingFiledAfterContinuing() async throws {
        let booking = makeIncomingBooking(id: "bk-1", status: .confirmed, daysAhead: 2)
        let rig = try await makeRig(bookings: [booking])
        defer { rig.cleanUp() }
        rig.policy.skipsUnreadable = true

        rig.sync.startListening(userId: "user-1")
        await rig.sync.syncAsync()

        let visits = try await rig.visits(bookingID: "bk-1")
        #expect(visits.count == 1)
        #expect(visits.first?.startsAt == booking.startsAt)
    }
}
