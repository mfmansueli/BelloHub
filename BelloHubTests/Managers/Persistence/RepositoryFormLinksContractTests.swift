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
        try await repository.update(reviewed)
        let stored = try await repository.formResponses(for: ana.id)
        #expect(stored.first?.answers == response.answers, "a review never rewrites what the client answered")
        #expect(try await repository.newFormResponses().isEmpty)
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
