//
//  MailboxMatchingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// What her clients send names its client (flow-mailbox): a check-in its visit, a request the phone the client typed,
/// or the client she chooses; an unmatched health form goes into the record she picks; a reported reaction rings once,
/// with the event only.
@MainActor
@Suite("MailboxService matching")
struct MailboxMatchingTests {
    private let itemID = MailboxRig.itemID

    private func sealCheckin(
        _ rig: MailboxRig, id: String, feeling: String, bookingID: String = MailboxRig.bookingID
    ) throws -> MailboxItem {
        let payload: [String: Any] = ["schema": 1, "bookingId": bookingID, "feeling": feeling, "note": "Red cheeks"]
        let envelope = try rig.keys.seal(payload, kind: .checkin, itemId: id)
        return MailboxRig.item(envelope, kind: .checkin, id: id)
    }

    @Test("A check-in names the client and the visit of its booking")
    func checkinNamesItsVisit() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        await rig.repository.setMailbox([try sealCheckin(rig, id: "ck-1", feeling: "good")])

        await rig.start()

        let match = try #require(rig.mailbox.messages.first?.match)
        let visit = try #require(try await rig.vaultRepository().appointments(for: rig.clientID).first)
        #expect(match.clientID == rig.clientID)
        #expect(match.appointmentID == visit.id)
        #expect(rig.notifier.posts.isEmpty, "feeling good does not ring")
    }

    @Test("A reported reaction rings once with the event only, its tap opens the card, a relaunch does not ring")
    func reactionRingsOnce() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        await rig.repository.setMailbox([try sealCheckin(rig, id: "ck-1", feeling: "reaction")])
        await rig.start()

        let post = try #require(rig.notifier.posts.first)
        #expect(rig.notifier.posts.count == 1)
        #expect(!post.title.contains("Ana") && !post.body.contains("Ana"), "no name on the lock screen")
        #expect(!post.body.contains("Red"), "not her words either")
        #expect(NotificationRoute(userInfo: post.userInfo) == .mailboxItem(id: "ck-1"))

        rig.mailbox.stopListening()
        rig.mailbox.startListening(userId: InboxRig.userID)
        await Wait.untilMain(timeout: .seconds(10)) { rig.mailbox.messages.count == 1 && !rig.mailbox.isSyncing }

        #expect(rig.notifier.posts.count == 1, "announced once per item")
    }

    @Test("A request names her by the phone she typed; with no match she chooses the client herself")
    func requestByTypedPhoneOrChosen() async throws {
        let rig = try await MailboxRig.make(withVisit: false)
        defer { rig.cleanUp() }
        var ana = try #require(try await rig.vaultRepository().client(id: rig.clientID))
        ana.phoneE164 = "+5511981234410"
        _ = try await rig.vaultRepository().save(ana)
        let typed: [String: Any] = ["request": "delete", "name": "Ana", "phone": "(11) 98123-4410"]
        let stranger: [String: Any] = ["request": "copy", "name": "Who", "phone": "+44 7700 900000"]
        await rig.repository.setMailbox([
            MailboxRig.item(
                try rig.keys.seal(typed, kind: .datarequest, itemId: "dr-1"), kind: .datarequest, id: "dr-1"
            ),
            MailboxRig.item(
                try rig.keys.seal(stranger, kind: .datarequest, itemId: "dr-2"), kind: .datarequest, id: "dr-2"
            )
        ])
        await rig.start()

        #expect(rig.mailbox.messages.first { $0.id == "dr-1" }?.match?.clientID == rig.clientID)
        #expect(rig.mailbox.messages.first { $0.id == "dr-2" }?.match == nil)

        rig.mailbox.assign(messageID: "dr-2", to: rig.clientID)

        #expect(rig.mailbox.messages.first { $0.id == "dr-2" }?.match == MailboxClientMatch(clientID: rig.clientID))
    }

    @Test("A check-in that came before its visit is named on a later sync")
    func checkinMatchedLater() async throws {
        let rig = try await MailboxRig.make(withVisit: false)
        defer { rig.cleanUp() }
        await rig.repository.setMailbox([try sealCheckin(rig, id: "ck-1", feeling: "okay")])
        await rig.start()
        #expect(rig.mailbox.messages.first?.match == nil)

        try await rig.addVisit()
        await rig.mailbox.syncAsync()

        #expect(rig.mailbox.messages.first?.match?.clientID == rig.clientID)
    }

    @Test("An unmatched health form goes into the record she chooses, once, and is acknowledged")
    func attachUnmatchedForm() async throws {
        let rig = try await MailboxRig.make(withVisit: false)
        defer { rig.cleanUp() }
        await rig.repository.setMailbox([MailboxRig.item(try rig.sealedIntake())])
        await rig.start()
        #expect(rig.mailbox.undecryptable.map(\.reason) == [.unmatched])

        let attached = await rig.mailbox.attach(itemID: itemID, to: rig.clientID)

        #expect(attached)
        #expect(rig.mailbox.undecryptable.isEmpty)
        #expect(try await rig.healthForms().count == 1)
        #expect(rig.mailbox.imports.map(\.clientID) == [rig.clientID])
        #expect(await rig.mailbox.attach(itemID: itemID, to: rig.clientID) == false, "nothing left to attach")
        let repository = rig.repository
        #expect(await Wait.until { await repository.writes.contains("acknowledgeMailboxItem:\(itemID)") })
    }

    @Test("Seeing one imported form clears only that one")
    func importSeenOneByOne() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        await rig.repository.setMailbox([MailboxRig.item(try rig.sealedIntake())])
        await rig.start()
        #expect(rig.mailbox.imports.count == 1)

        rig.mailbox.markImportSeen(id: "other")
        #expect(rig.mailbox.imports.count == 1)
        rig.mailbox.markImportSeen(id: itemID)
        #expect(rig.mailbox.imports.isEmpty)
    }
}
