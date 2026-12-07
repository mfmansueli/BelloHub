//
//  SharedQueueStoreTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CryptoKit
import Foundation
import SwiftData
import Testing

/// D210 on the real store (owner, 2026-12-07: a suggestion given up on the 15 Pro was still offered on the 18 Pro Max):
/// two iPhones, each with its own repository, over one synced store. A decision taken on one is in
/// the store, and once iCloud's import is announced (`CloudKitImportRelay` notifies the broadcaster) the other
/// device's queue drops the suggestion while the screen is open, with no relaunch.
@MainActor
@Suite("Shared queue state in the vault", .serialized)
struct SharedQueueStoreTests {
    private let clock = MutableClock()

    private struct Device {
        let repository: SwiftDataClientRecordRepository
        let queue: SendQueueService
    }

    private func makeDevices() throws -> (Device, Device) {
        let container = try VaultContainerFactory.make(storage: .inMemory)
        let key = SymmetricKey(size: .bits256)
        let clock = self.clock
        func device(_ name: String) -> Device {
            let repository = SwiftDataClientRecordRepository(
                modelContainer: container, codec: VaultFieldCodec(keys: FixedKeyProvider(key: key)),
                clock: { clock.now }, device: name
            )
            let queue = SendQueueService(vault: VaultService(repository: repository), now: { clock.now })
            queue.start(userID: "u1")
            return Device(repository: repository, queue: queue)
        }
        return (device("iphone-15"), device("iphone-18"))
    }

    @Test("A suggestion given up on one iPhone leaves the other's queue when iCloud's import arrives")
    func dismissArrives() async throws {
        let (first, second) = try makeDevices()
        let occurrence = "reminder:F4A3FC7B-E511-4A64-BF83-BF77E79555BF:1796745600"

        first.queue.dismiss([occurrence])
        await first.queue.settle()

        let stored = try await first.repository.sharedEntries(namespace: "sendQueue.decision")
        #expect(stored.map(\.key) == [occurrence], "the decision is in the vault, not only on this iPhone")
        let imported = await second.repository.changes
        imported.notify()
        #expect(await Wait.untilMain { second.queue.decisions[occurrence]?.dismissedAt != nil })
    }

    @Test("A decision written at the tap stays in the store when the app leaves the foreground right away (D216)")
    func writtenBeforeSuspend() async throws {
        let (first, _) = try makeDevices()
        first.queue.dismiss(["reminder:tap"])
        // The app leaves at once: the write is already asked, and the background task holds the app until it commits.
        #expect(VaultWriteActivity.shared.isActive, "the tap's write runs inside a background task")
        VaultService(repository: first.repository).keepPendingWritesAlive()
        let repository = first.repository
        #expect(await Wait.until {
            (try? await repository.sharedEntries(namespace: "sendQueue.decision").map(\.key)) == ["reminder:tap"]
        })
    }
}
