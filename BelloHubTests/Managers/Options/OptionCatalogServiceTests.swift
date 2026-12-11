//
//  OptionCatalogServiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("OptionCatalogService", .serialized)
struct OptionCatalogServiceTests {
    private func makeService() -> (OptionCatalogService, any ClientRecordRepository) {
        let repository: any ClientRecordRepository = InMemoryClientRecordRepository(clock: { TestClock.now })
        let service = OptionCatalogService(vault: VaultService(repository: repository), now: { TestClock.now })
        return (service, repository)
    }

    @Test("The same name twice is one option; each list keeps its own words")
    func noDuplicates() async throws {
        let (service, repository) = makeService()
        let first = try await service.add("Curl C", to: .preference)
        let again = try await service.add("  curl c ", to: .preference)
        try await service.add("Curl C", to: .preference)

        #expect(first.id == again.id)
        #expect(service.names(in: .preference) == ["Curl C"])
        #expect(service.names(in: .preference) == ["Curl C"])
        #expect(try await repository.savedOptions().count == 2)
    }

    @Test("Archiving hides an option from suggestions and keeps it; adding it again restores it")
    func archiveAndRestore() async throws {
        let (service, _) = makeService()
        let option = try await service.add("Lifting", to: .preference)
        try await service.setArchived(option.id, true)
        #expect(service.names(in: .preference).isEmpty)
        #expect(service.options(in: .preference, includingArchived: true).map(\.isArchived) == [true])

        let restored = try await service.add("lifting", to: .preference)
        #expect(restored.id == option.id)
        #expect(service.names(in: .preference) == ["Lifting"])
    }

    @Test("Renaming refuses a name that already exists in the list, and reorder keeps her order")
    func renameAndMove() async throws {
        let (service, _) = makeService()
        let peel = try await service.add("Peel", to: .preference)
        try await service.add("Mask", to: .preference)
        do {
            try await service.rename(peel.id, to: "MASK")
            Issue.record("a duplicate name was accepted")
        } catch {
            #expect(error as? OptionCatalogService.Problem == .duplicate(existing: "Mask"))
        }
        try await service.rename(peel.id, to: "Gentle peel")
        try await service.move(in: .preference, from: IndexSet(integer: 1), to: 0)

        #expect(service.names(in: .preference) == ["Mask", "Gentle peel"])
    }

    @Test("Deleting takes an option out of her list and the vault, archived or not; the same name later is a new one")
    func delete() async throws {
        let (service, repository) = makeService()
        let peel = try await service.add("Peel", to: .preference)
        let mask = try await service.add("Mask", to: .preference)
        try await service.setArchived(mask.id, true)

        try await service.delete(peel.id)
        try await service.delete(mask.id)

        #expect(service.options(in: .preference, includingArchived: true).isEmpty)
        #expect(try await repository.savedOptions().isEmpty)
        let again = try await service.add("peel", to: .preference)
        #expect(again.id != peel.id)
        #expect(service.names(in: .preference) == ["peel"])
    }

    @Test("Options come back after a reload, from the vault")
    func persisted() async throws {
        let (service, repository) = makeService()
        try await service.add("Fragrance-free", to: .preference)
        let fresh = OptionCatalogService(vault: VaultService(repository: repository))
        await fresh.loadIfNeeded()

        #expect(fresh.names(in: .preference) == ["Fragrance-free"])
    }

    @Test("Replacing a list writes the sheet's order, archives and deletes, and keeps the ids of kept words (D292)")
    func replaceList() async throws {
        let (service, repository) = makeService()
        let ice = try await service.add("Ice", to: .aftercare)
        try await service.add("Old", to: .aftercare)
        try await service.replaceList(.aftercare, active: ["SPF 50", "Ice"], archived: ["No sauna"])

        #expect(service.names(in: .aftercare) == ["SPF 50", "Ice"])
        #expect(service.options(in: .aftercare, includingArchived: true).first { $0.name == "Ice" }?.id == ice.id)
        let stored = try await repository.savedOptions().filter { $0.context == .aftercare }
        #expect(Set(stored.map(\.name)) == ["SPF 50", "Ice", "No sauna"])
        #expect(stored.first { $0.name == "No sauna" }?.isArchived == true)
    }
}
