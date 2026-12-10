//
//  RepositoryConsentReviewContractTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// D231: a consent signed by link waits for her look until she opens it, in both vaults, and the seen mark never goes
/// back, whatever is written over it later.
@Suite("Repository contract: consents to review", .serialized)
struct RepositoryConsentReviewContractTests {
    private let fixture = ContractFixture()

    @Test("Only the consents signed by link and not opened are to review, any client, newest first",
          arguments: RepositoryFlavor.allCases)
    func consentsToReview(flavor: RepositoryFlavor) async throws {
        let (repository, client) = try fixture.seeded(flavor)
        try await repository.save(client)
        let older = makeConsentRecord(clientID: client.id, daysAgo: 3, label: "Peel", source: .link)
        let newer = makeConsentRecord(clientID: client.id, daysAgo: 1, label: "Laser", source: .link)
        let seen = makeConsentRecord(clientID: client.id, daysAgo: 0, source: .link, seenAt: fixture.clock.now)
        let paper = makeConsentRecord(clientID: client.id, daysAgo: 0)
        for consent in [older, newer, seen, paper] { try await repository.save(consent) }

        let waiting = try await repository.consentsToReview()

        #expect(waiting.map(\.id) == [newer.id, older.id])
        #expect(waiting.first?.label == "Laser", "the sealed label is read for the row")
    }

    @Test("Writing a copy read before she opened it never brings the consent back to review",
          arguments: RepositoryFlavor.allCases)
    func seenWins(flavor: RepositoryFlavor) async throws {
        let (repository, client) = try fixture.seeded(flavor)
        try await repository.save(client)
        let unseen = makeConsentRecord(clientID: client.id, label: "Peel", source: .link)
        try await repository.save(unseen)
        try await repository.save(ConsentReviewRules.opened(unseen, now: fixture.clock.now))

        var stale = unseen
        stale.note = "Edited on the other iPhone"
        try await repository.save(stale)

        let stored = try #require(try await repository.consents(for: client.id).first)
        #expect(stored.seenAt == fixture.clock.now)
        #expect(stored.note == "Edited on the other iPhone")
        #expect(try await repository.consentsToReview().isEmpty)
    }
}
