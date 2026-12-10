//
//  SharedQueueStateTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D210 and D216, risks S1 and S2 of docs/plans/multi-device-2026-12.md: what she did with a message on one device is
/// done on every device, so no client gets the same reminder twice. Two services over one vault stand for two iPhones
/// once iCloud brought the change; the vault is the only copy.
@MainActor
@Suite("Shared queue state", .serialized)
struct SharedQueueStateTests {
    private final class Suites {
        var names: [String] = []

        func make() -> UserDefaults {
            let name = "shared-queue-\(UUID().uuidString)"
            names.append(name)
            return UserDefaults(suiteName: name) ?? .standard
        }

        func clean() {
            names.forEach { UserDefaults.standard.removePersistentDomain(forName: $0) }
        }
    }

    private let clock = MutableClock()

    @Test("A message sent from one iPhone's queue is sent on the other, with the chat app she used")
    func sendQueue() async throws {
        let vault = VaultService(repository: InMemoryClientRecordRepository())
        let clock = self.clock
        let first = SendQueueService(vault: vault, now: { clock.now })
        let second = SendQueueService(vault: vault, now: { clock.now })
        first.start(userID: "u1")
        second.start(userID: "u1")
        let client = UUID()

        first.markOpened(["reminder.v1"], clientID: client, channel: .whatsapp)
        first.neverSend(.aftercare, to: client)
        await first.settle()

        #expect(await Wait.untilMain { second.decisions["reminder.v1"]?.openedAt != nil })
        #expect(second.channel(for: client) == .whatsapp)
        #expect(second.optOuts == first.optOuts)

        second.markNotSent(["reminder.v1"])
        await second.settle()
        #expect(await Wait.untilMain { first.decisions["reminder.v1"]?.openedAt == nil })
    }

    @Test("The reminder hour set on one iPhone is the hour on the other, which tells the server the same (X3)")
    func notificationPrefs() async throws {
        let suites = Suites()
        defer { suites.clean() }
        let vault = VaultService(repository: InMemoryClientRecordRepository())
        let first = NotificationSettingsService(permissions: PermissionService(), defaults: suites.make())
        let second = NotificationSettingsService(permissions: PermissionService(), defaults: suites.make())
        first.startSharing(vault: vault)
        second.startSharing(vault: vault)
        var moved = 0
        second.reminderTimeDidChange = { moved += 1 }

        var changed = first.prefs
        changed.reminderTimeMinutes = 19 * 60 + 30
        try first.save(changed)
        await first.settleSharing()

        #expect(await Wait.untilMain { second.prefs.reminderTimeMinutes == 19 * 60 + 30 })
        #expect(moved == 1)
        first.stopSharing()
        second.stopSharing()
    }

    @Test("A follow-up marked sent on one iPhone rests on the other, and Alerts there reads the same decision (D216)")
    func followUps() async throws {
        let vault = VaultService(repository: InMemoryClientRecordRepository())
        let clock = self.clock
        func device() -> (FollowUpQueueService, SendQueueService) {
            let sendQueue = SendQueueService(vault: vault, now: { clock.now })
            let followUps = FollowUpQueueService(vault: vault, sendQueue: sendQueue, now: { clock.now })
            sendQueue.start(userID: "u1")
            followUps.start(userID: "u1")
            return (followUps, sendQueue)
        }
        let (first, _) = device()
        let (second, secondQueue) = device()

        first.markSent("return.c1")
        await first.settle()

        #expect(await Wait.untilMain { second.decisions["return.c1"]?.openedAt != nil })
        #expect(secondQueue.decisions["return.c1"]?.openedAt != nil, "one decision, the send queue's")
    }
}
