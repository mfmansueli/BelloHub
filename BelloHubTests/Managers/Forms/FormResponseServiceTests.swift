//
//  FormResponseServiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("FormResponseService")
struct FormResponseServiceTests {
    /// A vault the test opens and closes while the service holds it.
    @MainActor
    private final class Vault {
        var isOpen: Bool

        init(isOpen: Bool) { self.isOpen = isOpen }
    }

    private let repository = InMemoryClientRecordRepository()

    private func makeService(_ vault: Vault) -> FormResponseService {
        FormResponseService(source: { [repository] in vault.isOpen ? repository : nil }, now: { formsNow })
    }

    private func makeService() -> FormResponseService {
        FormResponseService(source: { [repository] in repository }, now: { formsNow })
    }

    @Test("Waiting answers and counts are read together; a form without answers counts zero only once counted")
    func loads() async throws {
        let service = makeService()
        #expect(service.count(for: makeID(1)) == nil, "not counted yet is not zero")
        _ = await repository.importFormResponse(makeFormResponse(source: "a"))
        _ = await repository.importFormResponse(makeFormResponse(source: "b", reviewedAt: formsNow))
        await service.load()
        #expect(service.count(for: makeID(1)) == 2)
        #expect(service.newCount(for: makeID(1)) == 1)
        #expect(service.count(for: makeID(2)) == 0)
        #expect(!service.countsFailed)
    }

    @Test("Answers that could not be counted are unknown, never zero, and reading again works")
    func unknownCounts() async {
        let vault = Vault(isOpen: false)
        let service = makeService(vault)
        _ = await repository.importFormResponse(makeFormResponse())
        await service.load()
        #expect(service.countsFailed)
        #expect(service.count(for: makeID(1)) == nil)
        #expect(!service.hasLoaded)

        vault.isOpen = true
        await service.load()
        #expect(!service.countsFailed && service.count(for: makeID(1)) == 1)
    }

    @Test("A failed second reading keeps the numbers shown and says they may be old")
    func failureKeepsShown() async {
        let vault = Vault(isOpen: true)
        let service = makeService(vault)
        _ = await repository.importFormResponse(makeFormResponse())
        await service.load()
        vault.isOpen = false
        await service.load()
        #expect(service.count(for: makeID(1)) == 1 && service.newResponses.count == 1)
        #expect(service.countsFailed)
    }

    @Test("Finishing a review takes the answer out of what waits, at once")
    func reviewed() async throws {
        let response = makeFormResponse()
        _ = await repository.importFormResponse(response)
        let service = makeService()
        await service.load()
        let before = service.revision
        let stored = try await service.review(response, note: "Ask about sun", decision: .historyOnly)
        #expect(stored.reviewedAt == formsNow && stored.note == "Ask about sun")
        #expect(service.newResponses.isEmpty)
        #expect(service.revision > before)
    }

    @Test("A lock while two readings are under way leaves nothing in memory")
    func clearsDuringReadings() async {
        _ = await repository.importFormResponse(makeFormResponse())
        let service = makeService()
        let first = Task.immediate { await service.load() }
        let second = Task.immediate { await service.load() }
        service.clear()
        await first.value
        await second.value
        #expect(service.newResponses.isEmpty && service.counts == nil && !service.hasLoaded)
    }

    @Test("A lock or a sign-out leaves nothing in memory")
    func clears() async {
        _ = await repository.importFormResponse(makeFormResponse())
        let service = makeService()
        await service.load()
        service.clear()
        #expect(service.newResponses.isEmpty && service.counts == nil && !service.hasLoaded)
    }

    @Test("Consents signed by link wait with the answers; opening one keeps it, at once and in the vault (D231)")
    func consentsToReview() async throws {
        let signed = makeConsentRecord(clientID: makeID(500), label: "Peel", source: .link)
        let paper = makeConsentRecord(clientID: makeID(500))
        await repository.save(signed)
        await repository.save(paper)
        let service = makeService()
        await service.load()
        #expect(service.newConsents == [ConsentToReview(signed)])

        let before = service.revision
        try await service.markSeen(signed)

        #expect(service.newConsents.isEmpty)
        #expect(service.revision > before, "the record reads its documents again")
        #expect(await repository.consents(for: makeID(500)).first { $0.id == signed.id }?.seenAt == formsNow)
        await service.load()
        #expect(service.newConsents.isEmpty)
    }

    @Test("A paper, or a consent already seen, is not written again when opened")
    func markSeenSkipsKept() async throws {
        let paper = makeConsentRecord(clientID: makeID(500))
        await repository.save(paper)
        let service = makeService()
        let before = service.revision
        try await service.markSeen(paper)
        #expect(service.revision == before)
        #expect(await repository.consents(for: makeID(500)).first?.seenAt == nil)
    }

    @Test("A failed reading keeps the consents shown, and a lock empties them")
    func consentsKeptOnFailureAndCleared() async {
        let vault = Vault(isOpen: true)
        let service = makeService(vault)
        await repository.save(makeConsentRecord(source: .link))
        await service.load()
        vault.isOpen = false
        await service.load()
        #expect(service.newConsents.count == 1)
        service.clear()
        #expect(service.newConsents.isEmpty)
    }
}
