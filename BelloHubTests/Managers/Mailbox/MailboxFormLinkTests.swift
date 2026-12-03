//
//  MailboxFormLinkTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D132: an answer through a form link is filed by the link the server tied to the item, which only her vault knows the
/// client of; the link id inside the envelope must say the same. Answers keep only what that version asks.
@MainActor
@Suite("MailboxService form links")
struct MailboxFormLinkTests {
    private let itemID = MailboxRig.itemID

    private func link(_ rig: MailboxRig, target: FormLinkTarget = .custom(formID: makeID(1), version: 1)) async throws
        -> FormLink {
        let link = makeFormLink(clientID: rig.clientID, target: target, createdAt: TestClock.now)
        try await rig.vaultRepository().save(link)
        return link
    }

    private func answers(linkID: String) -> [String: Any] {
        [
            "schema": 1, "linkId": linkID, "formID": makeID(1).uuidString.lowercased(), "version": 1,
            "localeId": "pt-BR", "submittedAt": "2026-10-01T14:00:00.000Z",
            "answers": [
                ["questionID": makeID(10).uuidString.lowercased(),
                 "value": ["choices": [makeID(12).uuidString.lowercased()]]],
                ["questionID": makeID(99).uuidString.lowercased(), "value": ["text": "not in this version"]]
            ]
        ]
    }

    private func item(_ envelope: SealedEnvelope, kind: MailboxKind, linkID: String) -> MailboxItem {
        MailboxItem(
            id: itemID, kind: kind, bookingId: "", formLinkId: linkID, keyId: envelope.keyId, sizeBytes: 900,
            createdAt: TestClock.now.addingTimeInterval(-600), envelope: envelope
        )
    }

    @Test("An answer to her form is kept in the client's record, new, with the link marked answered")
    func filesAnswer() async throws {
        let rig = try await MailboxRig.make(withVisit: false)
        defer { rig.cleanUp() }
        let forms = FakeFormVersions()
        rig.mailbox.forms = forms
        let made = try await link(rig)
        let sealed = try rig.keys.seal(answers(linkID: made.wireID), kind: .form, itemId: itemID)
        await rig.repository.setMailbox([item(sealed, kind: .form, linkID: made.wireID)])
        await rig.start()

        let stored = try await rig.vaultRepository().formResponses(for: rig.clientID)
        #expect(stored.count == 1)
        #expect(stored.first?.answers == makeAnswers([(10, choices(12))]), "only what version 1 asks is kept")
        #expect(stored.first?.isNew == true)
        let answered = try await rig.vaultRepository().formLinks().first
        #expect(answered?.answeredAt != nil && answered?.answerID == stored.first?.id)
        let repository = rig.repository
        #expect(await Wait.until { await repository.writes.contains("acknowledgeMailboxItem:\(MailboxRig.itemID)") })
        let alert = try #require(rig.notifier.posts.first)
        #expect(!alert.body.contains("Ana") && !alert.body.contains("Skin"), "the alert names the event only")
    }

    @Test("An answer that raced the request to turn the link off is filed, new, and the link says answered")
    func answerToALinkBeingTurnedOff() async throws {
        let rig = try await MailboxRig.make(withVisit: false)
        defer { rig.cleanUp() }
        let forms = FakeFormVersions()
        rig.mailbox.forms = forms
        defer { withExtendedLifetime(forms) {} }
        let made = try await link(rig)
        try await rig.vaultRepository().save(FormLinkRules.cancelRequested(made, now: TestClock.now))
        let sealed = try rig.keys.seal(answers(linkID: made.wireID), kind: .form, itemId: itemID)
        await rig.repository.setMailbox([item(sealed, kind: .form, linkID: made.wireID)])
        await rig.start()

        let stored = try await rig.vaultRepository().formResponses(for: rig.clientID)
        #expect(stored.count == 1 && stored.first?.isNew == true)
        let kept = try #require(try await rig.vaultRepository().formLinks().first)
        #expect(FormLinkRules.state(of: kept, now: TestClock.now) == .answered)
        #expect(kept.answerID == stored.first?.id && kept.cancelRequestedAt != nil)
    }

    @Test("The app closed between keeping the answer and marking its link: the next try points the link at that answer")
    func retryPointsAtTheStoredAnswer() async throws {
        let rig = try await MailboxRig.make(withVisit: false)
        defer { rig.cleanUp() }
        let forms = FakeFormVersions()
        rig.mailbox.forms = forms
        defer { withExtendedLifetime(forms) {} }
        let made = try await link(rig)
        let kept = makeFormResponse(clientID: rig.clientID, source: itemID, receivedAt: TestClock.now)
        _ = try await rig.vaultRepository().importFormResponse(kept)
        let sealed = try rig.keys.seal(answers(linkID: made.wireID), kind: .form, itemId: itemID)
        await rig.repository.setMailbox([item(sealed, kind: .form, linkID: made.wireID)])
        await rig.start()

        #expect(try await rig.vaultRepository().formResponses(for: rig.clientID).map(\.id) == [kept.id])
        #expect(try await rig.vaultRepository().formLinks().first?.answerID == kept.id)
    }

    @Test("The same for a health form: the link points at the one already in the record")
    func retryPointsAtTheStoredHealthForm() async throws {
        let rig = try await MailboxRig.make(withVisit: false)
        defer { rig.cleanUp() }
        let made = try await link(rig, target: .health(version: 3))
        let kept = HealthForm(
            id: makeID(700), clientID: rig.clientID, formVersion: 3, filledBy: .client, isForMinor: false,
            signedAt: TestClock.now, importedFromItemID: itemID, answers: [:], minorName: nil
        )
        _ = try await rig.vaultRepository().importHealthForm(kept)
        var payload = MailboxRig.intake(bookingID: "")
        payload["linkId"] = made.wireID
        let sealed = try rig.keys.seal(payload, kind: .intake, itemId: itemID)
        await rig.repository.setMailbox([item(sealed, kind: .intake, linkID: made.wireID)])
        await rig.start()

        #expect(try await rig.healthForms().map(\.id) == [kept.id])
        #expect(try await rig.vaultRepository().formLinks().first?.answerID == kept.id)
    }

    @Test("An envelope naming another link than the one the server tied it to is never filed")
    func forgedLinkIsUnmatched() async throws {
        let rig = try await MailboxRig.make(withVisit: false)
        defer { rig.cleanUp() }
        let forms = FakeFormVersions()
        rig.mailbox.forms = forms
        defer { withExtendedLifetime(forms) {} }
        let made = try await link(rig)
        let sealed = try rig.keys.seal(answers(linkID: UUID().uuidString.lowercased()), kind: .form, itemId: itemID)
        await rig.repository.setMailbox([item(sealed, kind: .form, linkID: made.wireID)])
        await rig.start()

        #expect(try await rig.vaultRepository().formResponses(for: rig.clientID).isEmpty)
        #expect(rig.mailbox.undecryptable.map(\.reason) == [.unmatched])
        #expect(MailboxAlerts.make(
            messages: [], undecryptable: rig.mailbox.undecryptable, imports: [], clientNames: [:]
        ).items.isEmpty, "an unmatched form answer waits quietly for its link")
    }

    @Test("The health form through a form link is filed to the link's client, with no booking")
    func healthThroughLink() async throws {
        let rig = try await MailboxRig.make(withVisit: false)
        defer { rig.cleanUp() }
        let made = try await link(rig, target: .health(version: 3))
        var payload = MailboxRig.intake(bookingID: "")
        payload["linkId"] = made.wireID
        let sealed = try rig.keys.seal(payload, kind: .intake, itemId: itemID)
        await rig.repository.setMailbox([item(sealed, kind: .intake, linkID: made.wireID)])
        await rig.start()

        #expect(try await rig.healthForms().count == 1)
        #expect(try await rig.vaultRepository().formLinks().first?.answeredAt != nil)
    }
}
