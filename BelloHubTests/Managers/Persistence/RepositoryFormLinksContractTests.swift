//
//  RepositoryFormLinksContractTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("Repository contract: form links and answers", .serialized)
struct RepositoryFormLinksContractTests {
    private let fixture = ContractFixture()

    @Test("A link is kept, updated in place and deleted", arguments: RepositoryFlavor.allCases)
    func links(flavor: RepositoryFlavor) async throws {
        let (repository, ana) = try fixture.seeded(flavor)
        _ = try await repository.save(ana)
        let link = makeFormLink(clientID: ana.id)
        try await repository.save(link)
        let shared = FormLinkRules.shared(link, via: .whatsApp, now: formsNow)
        try await repository.save(shared)

        #expect(try await repository.formLinks() == [shared])
        try await repository.deleteFormLink(id: link.id)
        #expect(try await repository.formLinks().isEmpty)
    }

    @Test("The same answer arriving twice is kept once; reviewing it keeps its answers",
          arguments: RepositoryFlavor.allCases)
    func responses(flavor: RepositoryFlavor) async throws {
        let (repository, ana) = try fixture.seeded(flavor)
        _ = try await repository.save(ana)
        let response = makeFormResponse(clientID: ana.id, source: "item-1")

        #expect(try await repository.importFormResponse(response))
        #expect(try await !repository.importFormResponse(makeFormResponse(clientID: ana.id, source: "item-1")))
        #expect(try await repository.newFormResponses().map(\.id) == [response.id])
        #expect(try await repository.formResponseCounts() == [response.formID: 1])

        var reviewed = response
        reviewed.reviewedAt = formsNow
        reviewed.answers = []
        try await repository.update(reviewed, basedOn: response)
        let stored = try await repository.formResponses(for: ana.id)
        #expect(stored.first?.answers == response.answers, "a review never rewrites what the client answered")
        #expect(try await repository.newFormResponses().isEmpty)
    }

    @Test("An answer opened before it was reviewed elsewhere never undoes that review",
          arguments: RepositoryFlavor.allCases)
    func olderCopyKeepsNewerReview(flavor: RepositoryFlavor) async throws {
        let (repository, ana) = try fixture.seeded(flavor)
        _ = try await repository.save(ana)
        let opened = makeFormResponse(clientID: ana.id)
        _ = try await repository.importFormResponse(opened)
        let elsewhere = FormReviewRules.reviewed(opened, note: "Asked about sun", decision: .historyOnly, now: formsNow)
        try await repository.update(elsewhere, basedOn: opened)

        var stale = opened
        stale.note = "Patch test first"
        let stored = try await repository.update(stale, basedOn: opened)

        #expect(stored.reviewedAt == formsNow)
        #expect(stored.note == "Asked about sun\n\nPatch test first", "both notes are kept")
        #expect(try await repository.newFormResponses().isEmpty)
    }

    @Test("An older copy of a link never takes back its answer or its end", arguments: RepositoryFlavor.allCases)
    func olderLinkCopy(flavor: RepositoryFlavor) async throws {
        let (repository, ana) = try fixture.seeded(flavor)
        _ = try await repository.save(ana)
        let link = makeFormLink(clientID: ana.id)
        try await repository.save(link)
        try await repository.save(FormLinkRules.answered(link, answerID: makeID(7), at: formsNow))

        try await repository.save(FormLinkRules.cancelRequested(link, now: formsNow))

        let stored = try #require(try await repository.formLinks().first)
        #expect(stored.answerID == makeID(7) && stored.answeredAt == formsNow)
        #expect(stored.cancelRequestedAt == formsNow)
    }

    @Test("One form's answers, newest first, every version and client; counted without opening them",
          arguments: RepositoryFlavor.allCases)
    func responsesOfForm(flavor: RepositoryFlavor) async throws {
        let repository = try flavor.make(clock: fixture.clock)
        let ana = makeClient(name: "Ana Costa")
        let bia = makeClient(name: "Bia Lima")
        for client in [ana, bia] { _ = try await repository.save(client) }
        _ = try await repository.importFormResponse(makeFormResponse(clientID: ana.id, source: "a"))
        _ = try await repository.importFormResponse(makeFormResponse(
            clientID: bia.id, version: 2, source: "b", receivedAt: formsNow.addingTimeInterval(60)
        ))
        _ = try await repository.importFormResponse(makeFormResponse(
            clientID: ana.id, formID: makeID(2), source: "c"
        ))
        #expect(try await repository.formResponses(toForm: makeID(1)).map(\.sourceItemID) == ["b", "a"])
        #expect(try await repository.formResponseCounts() == [makeID(1): 2, makeID(2): 1])
    }

    @Test("Links and answers go with the client's data and move with a merge", arguments: RepositoryFlavor.allCases)
    func deleteAndMerge(flavor: RepositoryFlavor) async throws {
        let repository = try flavor.make(clock: fixture.clock)
        let ana = makeClient(name: "Ana Costa")
        let bia = makeClient(name: "Bia Lima")
        let carla = makeClient(name: "Carla Dias")
        for client in [ana, bia, carla] { _ = try await repository.save(client) }
        try await repository.save(makeFormLink(clientID: ana.id))
        try await repository.save(makeFormLink(clientID: bia.id))
        _ = try await repository.importFormResponse(makeFormResponse(clientID: ana.id, source: "a"))
        _ = try await repository.importFormResponse(makeFormResponse(clientID: bia.id, source: "b"))

        try await repository.deleteClient(id: ana.id)
        _ = try await repository.mergeClient(keeping: carla.id, merging: bia.id, takingFromMerged: [])

        #expect(try await repository.formLinks().map(\.clientID) == [carla.id])
        #expect(try await repository.formResponses(for: ana.id).isEmpty)
        #expect(try await repository.formResponses(for: carla.id).map(\.sourceItemID) == ["b"])
    }
}
