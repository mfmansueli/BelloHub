//
//  ClientDocumentGroupsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientDocumentGroups")
struct ClientDocumentGroupsTests {
    private let link = ClientFormLinkStatus(
        id: "l1", formTitle: "Skin", isShared: true, at: TestClock.days(-1),
        link: makeFormLink(createdAt: TestClock.days(-1), sharedAt: TestClock.days(-1))
    )

    private func answer(_ daysAgo: Int, reviewed: Bool) -> ClientFormAnswerLine {
        ClientFormAnswerLine(
            id: UUID(), formTitle: "Skin", version: 1, at: TestClock.days(-daysAgo), isReviewed: reviewed
        )
    }

    @Test("Nothing to show is empty")
    func empty() {
        #expect(ClientDocumentGroups(links: [], forms: [], newFormIDs: [], answers: [], papers: []).isEmpty)
    }

    @Test("A link waits; everything else is on file, newest first, each once; what she has not opened has the dot")
    func groups() {
        let new = makeHealthForm(signedAt: TestClock.days(-2))
        let old = makeHealthForm(signedAt: TestClock.days(-90))
        let undated = makeHealthForm(signedAt: nil)
        let toSee = answer(1, reviewed: false)
        let seen = answer(30, reviewed: true)
        let consent = makeConsentRecord(daysAgo: 10)
        let found = ClientDocumentGroups(
            links: [link], forms: [old, undated, new], newFormIDs: [new.id], answers: [seen, toSee],
            papers: [.consent(consent)]
        )
        #expect(found.waiting == [.link(link)])
        #expect(found.kept == [
            .answer(toSee), .healthForm(new), .consent(consent), .answer(seen), .healthForm(old), .healthForm(undated)
        ])
        #expect(found.newIDs == [ClientDocument.answer(toSee).id, ClientDocument.healthForm(new).id])
        let all = found.waiting + found.kept
        #expect(Set(all.map(\.id)).count == all.count)
    }

    @Test("A patch test seen later waits; a file the client sent has the dot until opened; hers has none")
    func filesAndPatchTests() {
        let document = ConsentDocument(kind: .file, fileName: "a.pdf", contentType: "com.adobe.pdf", data: Data([1]))
        // An hour after the patch test was read, so the two never tie on the day.
        let sent = ClientFile(
            clientID: UUID(), createdAt: TestClock.days(-1).addingTimeInterval(3600), fromClient: true,
            document: document
        )
        let opened = ClientFile(
            clientID: UUID(), createdAt: TestClock.days(-4), fromClient: true, seenAt: TestClock.now, document: document
        )
        let hers = ClientFile(clientID: UUID(), createdAt: TestClock.days(-2), document: document)
        let waiting = PatchTest(
            id: UUID(), clientID: UUID(), testedAt: TestClock.days(-1), observedHours: 48, product: "Dye", area: nil,
            result: nil, notes: nil
        )
        var read = waiting
        read.result = .noReaction
        let found = ClientDocumentGroups(
            links: [], forms: [], newFormIDs: [], answers: [], papers: [.patchTest(waiting), .patchTest(read)],
            files: [sent, opened, hers]
        )
        #expect(found.waiting == [.patchTest(waiting)])
        #expect(found.kept == [.file(sent), .patchTest(read), .file(hers), .file(opened)])
        #expect(found.isNew(.file(sent)))
        #expect(!found.isNew(.file(opened)) && !found.isNew(.file(hers)))
    }

    @Test("A consent signed by link has the dot until she opens it (D231); a paper and an opened one have none")
    func consentsByLink() {
        let signed = makeConsentRecord(daysAgo: 1, source: .link)
        let opened = makeConsentRecord(daysAgo: 2, source: .link, seenAt: TestClock.now)
        let paper = makeConsentRecord(daysAgo: 3)
        let found = ClientDocumentGroups(
            links: [], forms: [], newFormIDs: [], answers: [],
            papers: [.consent(paper), .consent(opened), .consent(signed)]
        )
        #expect(found.kept == [.consent(signed), .consent(opened), .consent(paper)])
        #expect(found.newIDs == [ClientDocument.consent(signed).id])
    }
}
