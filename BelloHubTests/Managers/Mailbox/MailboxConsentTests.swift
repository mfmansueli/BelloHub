//
//  MailboxConsentTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D188 G5, D191: a consent signed by link is filed by the link the server bound it to, signed, with no Alert.
@MainActor
@Suite("MailboxService consents by link")
struct MailboxConsentTests {
    private let itemID = MailboxRig.itemID

    private func item(_ envelope: SealedEnvelope, linkID: String) -> MailboxItem {
        MailboxItem(
            id: itemID, kind: .consentSignature, bookingId: "", formLinkId: linkID, keyId: envelope.keyId,
            sizeBytes: 900, createdAt: TestClock.now.addingTimeInterval(-600), envelope: envelope
        )
    }

    @Test("A signature is filed as a signed consent of the link's client, the link answered, acknowledged, no Alert")
    func filesSignature() async throws {
        let rig = try await MailboxRig.make(withVisit: false)
        defer { rig.cleanUp() }
        let form = makeConsentForm()
        let forms = FakeFormVersions(forms: [form])
        rig.mailbox.forms = forms
        defer { withExtendedLifetime(forms) {} }
        let link = makeConsentLink(form: form, clientID: rig.clientID)
        try await rig.vaultRepository().save(link)
        let sealed = try rig.keys.seal(
            makeSignatureJSON(form: form, link: link), kind: .consentSignature, itemId: itemID
        )
        await rig.repository.setMailbox([item(sealed, linkID: link.wireID)])
        await rig.start()

        let repository = rig.repository
        #expect(await Wait.until { await repository.writes.contains("acknowledgeMailboxItem:\(MailboxRig.itemID)") })
        let consents = try await rig.vaultRepository().consents(for: rig.clientID)
        let consent = try #require(consents.first)
        #expect(consents.count == 1 && consent.isSigned && consent.source == .link && consent.id == link.id)
        #expect(consent.signature?.drawing == tinySignaturePNG && consent.textHash == form.consent?.hash)
        let answered = try await rig.vaultRepository().formLinks().first
        #expect(answered?.answerID == consent.id && answered?.answeredAt != nil)
        #expect(rig.notifier.posts.isEmpty, "a signature is done, not something to check: no Alert")
    }

    @Test("G7 (D200): the consent of a booking is filed into the client of that visit, signed, acknowledged, no Alert")
    func filesBookingConsent() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        let form = makeConsentForm()
        let forms = FakeFormVersions(forms: [form])
        rig.mailbox.forms = forms
        defer { withExtendedLifetime(forms) {} }
        var json = makeSignatureJSON(form: form)
        json["linkId"] = nil
        json["bookingId"] = MailboxRig.bookingID
        let sealed = try rig.keys.seal(json, kind: .consentSignature, itemId: itemID)
        await rig.repository.setMailbox([MailboxRig.item(sealed, kind: .consentSignature)])
        await rig.start()

        let repository = rig.repository
        #expect(await Wait.until { await repository.writes.contains("acknowledgeMailboxItem:\(MailboxRig.itemID)") })
        let consent = try #require(try await rig.vaultRepository().consents(for: rig.clientID).first)
        #expect(consent.isSigned && consent.source == .link && consent.label == form.title)
        #expect(consent.id == MailboxItemUUID.make(itemID: MailboxRig.itemID) && consent.textHash == form.consent?.hash)
        #expect(rig.notifier.posts.isEmpty)
    }

    @Test("G7: a booking's consent naming another booking than the server's waits unmatched")
    func otherBooking() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        let form = makeConsentForm()
        let forms = FakeFormVersions(forms: [form])
        rig.mailbox.forms = forms
        defer { withExtendedLifetime(forms) {} }
        var json = makeSignatureJSON(form: form)
        json["linkId"] = nil
        json["bookingId"] = "bk-other"
        let sealed = try rig.keys.seal(json, kind: .consentSignature, itemId: itemID)
        await rig.repository.setMailbox([MailboxRig.item(sealed, kind: .consentSignature)])
        await rig.start()

        let mailbox = rig.mailbox
        #expect(await Wait.untilMain { mailbox.undecryptable.contains { $0.id == MailboxRig.itemID } })
        #expect(try await rig.vaultRepository().consents(for: rig.clientID).isEmpty)
    }

    @Test("A signature to a link this iPhone does not know waits unmatched and is not acknowledged")
    func unknownLink() async throws {
        let rig = try await MailboxRig.make(withVisit: false)
        defer { rig.cleanUp() }
        let form = makeConsentForm()
        let forms = FakeFormVersions(forms: [form])
        rig.mailbox.forms = forms
        defer { withExtendedLifetime(forms) {} }
        let link = makeConsentLink(form: form, clientID: rig.clientID)
        let sealed = try rig.keys.seal(
            makeSignatureJSON(form: form, link: link), kind: .consentSignature, itemId: itemID
        )
        await rig.repository.setMailbox([item(sealed, linkID: link.wireID)])
        await rig.start()

        let mailbox = rig.mailbox
        #expect(await Wait.untilMain { mailbox.undecryptable.contains { $0.id == MailboxRig.itemID } })
        #expect(try await rig.vaultRepository().consents(for: rig.clientID).isEmpty)
        #expect(await !rig.repository.writes.contains("acknowledgeMailboxItem:\(MailboxRig.itemID)"))
    }
}
