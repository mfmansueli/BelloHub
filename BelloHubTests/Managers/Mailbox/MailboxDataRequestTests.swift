//
//  MailboxDataRequestTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// JOURNEY-01: a client's data request from the card to "handled" in `MailboxService` (+DataRequests): its steps
/// survive a relaunch, handling it logs it on Privacy, and a deletion is told only once the server confirmed it (D74),
/// against the fake inbox server and the real outbound queue.
@MainActor
@Suite("MailboxService data requests")
struct MailboxDataRequestTests {
    @Test("A data request's steps survive a relaunch, and handling it logs when it came and when she answered")
    func dataRequestRoundTrip() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        let payload: [String: Any] = [
            "request": "delete", "name": "Ana Costa", "phone": "+5511981234410",
            "submittedAt": "2026-10-01T13:00:00.000Z"
        ]
        let envelope = try rig.keys.seal(payload, kind: .datarequest, itemId: "dr-1")
        await rig.repository.setMailbox([MailboxRig.item(envelope, kind: .datarequest, id: "dr-1")])
        await rig.start()
        let sent = try #require(PayloadInstant.parse("2026-10-01T13:00:00.000Z"))
        #expect(rig.mailbox.receivedAt(itemID: "dr-1") == sent, "the deadline counts from the client's request")

        rig.mailbox.noteDataRequest(.exported, itemID: "dr-1")
        rig.mailbox.noteDataRequest(.deleted, itemID: "dr-1")
        #expect(rig.mailbox.canTell(itemID: "dr-1", isDeletion: true))

        rig.mailbox.stopListening()
        #expect(rig.mailbox.dataRequests.isEmpty)
        rig.mailbox.startListening(userId: InboxRig.userID)
        let mailbox = rig.mailbox
        #expect(await Wait.untilMain { !mailbox.messages.isEmpty })
        let progress = try #require(rig.mailbox.dataRequests["dr-1"])
        #expect(progress.exportedAt == TestClock.now && progress.deletedAt == TestClock.now && progress.toldAt == nil)

        rig.mailbox.markHandled(messageID: "dr-1")

        #expect(rig.mailbox.dataRequests["dr-1"] == nil)
        #expect(rig.mailbox.answeredRequests == [
            AnsweredDataRequest(id: "dr-1", isDeletion: true, receivedAt: sent, answeredAt: TestClock.now)
        ])
    }

    @Test("D74: offline, Tell waits while the server deletion is queued, and is offered once the server confirmed it")
    func tellWaitsForTheServerDeletion() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        let payload: [String: Any] = ["request": "delete", "name": "Ana Costa", "phone": "+5511981234410"]
        let envelope = try rig.keys.seal(payload, kind: .datarequest, itemId: "dr-1")
        await rig.repository.setMailbox([MailboxRig.item(envelope, kind: .datarequest, id: "dr-1")])
        await rig.start()
        await rig.repository.setWriteFailure(.unreachable)
        let deletion = ClientDataDeletionService(vault: rig.inbox.vault, queue: rig.queue)

        let serverActions = try await deletion.deleteClientData(clientID: rig.clientID)
        rig.mailbox.noteDeletion(itemID: "dr-1", serverActions: serverActions)

        let queue = rig.queue
        #expect(await Wait.untilMain { queue.waitingOn == .unreachable && !queue.isFlushing })
        #expect(serverActions.count == 1, "her visit from bk-1 is on the server")
        #expect(rig.mailbox.deletionWaits(itemID: "dr-1"))
        #expect(!rig.mailbox.canTell(itemID: "dr-1", isDeletion: true))

        await rig.repository.setWriteFailure(nil)
        queue.flush()

        let mailbox = rig.mailbox
        #expect(await Wait.untilMain { queue.pending.isEmpty })
        #expect(await rig.repository.writes.contains("deleteClientServerData:-:bk-1"))
        #expect(!mailbox.deletionWaits(itemID: "dr-1"))
        #expect(mailbox.canTell(itemID: "dr-1", isDeletion: true))
    }

    @Test("D74: a refused deletion stays failed across a relaunch; Try again resends it, then Tell is offered")
    func refusedDeletionIsTriedAgain() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        let payload: [String: Any] = ["request": "delete", "name": "Ana Costa", "phone": "+5511981234410"]
        let envelope = try rig.keys.seal(payload, kind: .datarequest, itemId: "dr-1")
        await rig.repository.setMailbox([MailboxRig.item(envelope, kind: .datarequest, id: "dr-1")])
        await rig.start()
        await rig.repository.setWriteFailure(.rejected)
        let deletion = ClientDataDeletionService(vault: rig.inbox.vault, queue: rig.queue)

        let serverActions = try await deletion.deleteClientData(clientID: rig.clientID)
        rig.mailbox.noteDeletion(itemID: "dr-1", serverActions: serverActions)

        let queue = rig.queue
        let mailbox = rig.mailbox
        #expect(await Wait.untilMain { mailbox.deletion(itemID: "dr-1") == .failed })
        #expect(queue.pending.isEmpty, "a refusal for good leaves the queue")
        #expect(queue.refused.map(\.id) == serverActions, "the refused deletion is kept for a retry")
        #expect(!mailbox.canTell(itemID: "dr-1", isDeletion: true))
        #expect(await rig.repository.writes.contains("deleteClientServerData:-:bk-1") == false)

        rig.mailbox.stopListening()
        rig.mailbox.startListening(userId: InboxRig.userID)
        #expect(await Wait.untilMain { !mailbox.messages.isEmpty })
        #expect(mailbox.deletion(itemID: "dr-1") == .failed, "the refusal survives a relaunch")

        await rig.repository.setWriteFailure(nil)
        mailbox.retryDeletion(itemID: "dr-1")

        #expect(await Wait.untilMain { queue.pending.isEmpty && !queue.isFlushing })
        #expect(await rig.repository.writes.contains("deleteClientServerData:-:bk-1"))
        #expect(queue.refused.isEmpty)
        #expect(mailbox.deletion(itemID: "dr-1") == .confirmed)
        #expect(mailbox.canTell(itemID: "dr-1", isDeletion: true))
    }

    @Test("D74: handling a request whose deletion was refused lets the kept deletion go")
    func handledLetsTheRefusedDeletionGo() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        let payload: [String: Any] = ["request": "delete", "name": "Ana Costa", "phone": "+5511981234410"]
        let envelope = try rig.keys.seal(payload, kind: .datarequest, itemId: "dr-1")
        await rig.repository.setMailbox([MailboxRig.item(envelope, kind: .datarequest, id: "dr-1")])
        await rig.start()
        await rig.repository.setWriteFailure(.rejected)
        let deletion = ClientDataDeletionService(vault: rig.inbox.vault, queue: rig.queue)
        let serverActions = try await deletion.deleteClientData(clientID: rig.clientID)
        rig.mailbox.noteDeletion(itemID: "dr-1", serverActions: serverActions)
        let queue = rig.queue
        #expect(await Wait.untilMain { !queue.refused.isEmpty })

        rig.mailbox.markHandled(messageID: "dr-1")

        #expect(queue.refused.isEmpty)
    }
}
