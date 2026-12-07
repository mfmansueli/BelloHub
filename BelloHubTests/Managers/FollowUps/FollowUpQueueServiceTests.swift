//
//  FollowUpQueueServiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FollowUpQueueService")
@MainActor
struct FollowUpQueueServiceTests {
    /// One device: the send queue and the follow-up list, both started as `RootView` does.
    private func makeService(_ vault: VaultService) -> FollowUpQueueService {
        let sendQueue = SendQueueService(vault: vault, now: { TestClock.now })
        sendQueue.start(userID: "maria")
        return FollowUpQueueService(vault: vault, sendQueue: sendQueue, now: { TestClock.now })
    }

    @Test("Decisions go to the send queue (D216) and visit closings to the vault, and both come back after a relaunch")
    func persists() async throws {
        let vault = VaultService(repository: InMemoryClientRecordRepository())
        let first = makeService(vault)
        first.start(userID: "maria")
        first.snooze("returnDue:a")
        first.markSent("notBack:b")
        let closing = VisitClosing(id: UUID(), clientID: UUID(), serviceName: "Glow", recordCreatedAt: TestClock.now)
        first.save(closing)
        await first.settle()

        let again = makeService(vault)
        again.start(userID: "maria")
        #expect(await Wait.untilMain { again.closing(for: closing.id) == closing })
        #expect(await Wait.untilMain { again.decisions.count == 2 })
        #expect(again.decisions["returnDue:a"]?.snoozedUntil == TestClock.days(7))
        #expect(again.decisions["notBack:b"]?.openedAt == TestClock.now)
        #expect(again.decisions["notBack:b"]?.snoozedUntil == TestClock.days(14))

        again.complete(recordID: closing.id)
        #expect(again.closing(for: closing.id)?.isComplete == true)
        again.restore("returnDue:a")
        #expect(again.decisions["returnDue:a"] == nil)
        again.stop()
        #expect(again.closings.isEmpty)
    }
}
