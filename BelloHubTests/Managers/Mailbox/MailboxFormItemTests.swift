//
//  MailboxFormItemTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D188 C5: the photos and files a client sends with a form land in her record, marked as hers, once each.
@MainActor
@Suite("MailboxService form items")
struct MailboxFormItemTests {
    private let itemID = MailboxRig.itemID

    private func payload(linkID: String) -> [String: Any] {
        [
            "schema": 1, "linkId": linkID, "questionID": makeID(10).uuidString.lowercased(), "index": 0,
            "contentType": "application/pdf", "fileName": "blood-test.pdf",
            "data": Data("%PDF-1.4 test".utf8).base64EncodedString(), "submittedAt": "2026-10-01T14:00:00.000Z"
        ]
    }

    private func item(_ envelope: SealedEnvelope, linkID: String) -> MailboxItem {
        MailboxItem(
            id: itemID, kind: .formFile, bookingId: "", formLinkId: linkID, keyId: envelope.keyId, sizeBytes: 900,
            createdAt: TestClock.now.addingTimeInterval(-600), envelope: envelope
        )
    }

    @Test("A file the client sent lands in her files, from the client and new, and the item is acknowledged")
    func filesAFile() async throws {
        let rig = try await MailboxRig.make(withVisit: false)
        defer { rig.cleanUp() }
        let link = makeFormLink(
            clientID: rig.clientID, target: .custom(formID: makeID(1), version: 1), createdAt: TestClock.now
        )
        try await rig.vaultRepository().save(link)
        let sealed = try rig.keys.seal(payload(linkID: link.wireID), kind: .formFile, itemId: itemID)
        await rig.repository.setMailbox([item(sealed, linkID: link.wireID)])
        await rig.start()

        let repository = rig.repository
        #expect(await Wait.until { await repository.writes.contains("acknowledgeMailboxItem:\(MailboxRig.itemID)") })
        let files = try await rig.vaultRepository().clientFiles(for: rig.clientID)
        #expect(files.count == 1)
        #expect(files.first?.fromClient == true && files.first?.isNew == true)
        #expect(files.first?.document.fileName == "blood-test.pdf")
        #expect(files.first?.id == MailboxItemUUID.make(itemID: itemID))
    }

    @Test("The same item read twice is kept once")
    func idempotent() async throws {
        let rig = try await MailboxRig.make(withVisit: false)
        defer { rig.cleanUp() }
        let file = ClientFile(
            id: MailboxItemUUID.make(itemID: itemID), clientID: rig.clientID, createdAt: TestClock.now,
            fromClient: true, document: ConsentDocument(
                kind: .file, fileName: "a.pdf", contentType: "com.adobe.pdf", data: Data([1])
            )
        )
        #expect(try await rig.vaultRepository().importClientFile(file))
        #expect(try await !rig.vaultRepository().importClientFile(file))
        #expect(try await rig.vaultRepository().clientFiles(for: rig.clientID).count == 1)
    }

    @Test("The item id gives the same file id every time, and another item another id")
    func stableIDs() {
        #expect(MailboxItemUUID.make(itemID: "a") == MailboxItemUUID.make(itemID: "a"))
        #expect(MailboxItemUUID.make(itemID: "a") != MailboxItemUUID.make(itemID: "b"))
    }
}
