//
//  MailboxFormFilingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// SEC-03 and D82: a health form goes into a record by itself only through her own visit of the booking the server tied
/// to the item; the booking id written inside the envelope never decides, and a name (or a typed phone) only makes a
/// client likely, filed once she confirms.
@MainActor
@Suite("MailboxService form filing")
struct MailboxFormFilingTests {
    private let itemID = MailboxRig.itemID

    @Test("A form sealed for her client's booking but sent through another booking's link is never filed")
    func forgedBookingIDIsUnmatched() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        // The envelope names bk-1 (her client's visit); the server tied the item to the sender's own booking.
        await rig.repository.setMailbox([MailboxRig.item(try rig.sealedIntake(), bookingID: "bk-stranger")])
        await rig.start()

        #expect(try await rig.healthForms().isEmpty)
        #expect(rig.mailbox.undecryptable.map(\.reason) == [.unmatched])
        #expect(rig.mailbox.undecryptable.first?.likelyClientID == nil, "a forged form looks like nobody")
    }

    @Test("An older form whose booking is gone is never filed by its name: it looks like her until she confirms")
    func nameOnlyWaitsForHer() async throws {
        let rig = try await MailboxRig.make(withVisit: false)
        defer { rig.cleanUp() }
        var payload = MailboxRig.intake(bookingID: "bk-gone")
        payload["schema"] = 1
        payload["clientName"] = "ana costa"
        let sealed = try rig.keys.seal(payload, kind: .intake, itemId: itemID)
        await rig.repository.setMailbox([MailboxRig.item(sealed, bookingID: "bk-gone")])
        await rig.start()

        #expect(try await rig.healthForms().isEmpty)
        #expect(rig.mailbox.undecryptable.first?.likelyClientID == rig.clientID)
        let alerts = MailboxAlerts.make(
            messages: [], undecryptable: rig.mailbox.undecryptable, imports: [],
            clientNames: [rig.clientID: "Ana Costa"]
        )
        guard case .unmatched(_, true, let likely)? = alerts.items.first else {
            Issue.record("no unmatched form card")
            return
        }
        #expect(likely?.clientID == rig.clientID)

        #expect(await rig.mailbox.attach(itemID: itemID, to: rig.clientID))
        #expect(try await rig.healthForms().count == 1)
    }

    @Test("Her own visit of the item's booking still files the form by itself")
    func ownVisitFiles() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        await rig.repository.setMailbox([MailboxRig.item(try rig.sealedIntake())])
        await rig.start()

        #expect(try await rig.healthForms().count == 1)
        #expect(rig.mailbox.undecryptable.isEmpty)
    }
}
