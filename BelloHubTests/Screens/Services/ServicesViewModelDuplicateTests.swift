//
//  ServicesViewModelDuplicateTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// "Same service twice" (D211): offered once, merged only with her yes, and "Keep both" is remembered.
@MainActor
@Suite("ServicesViewModel: same service twice")
struct ServicesViewModelDuplicateTests {
    private struct World {
        let model: ServicesViewModel
        let repository: InMemoryClientRecordRepository
        let defaults: UserDefaults
        let suite: String
    }

    private func makeWorld() async throws -> World {
        let repository = InMemoryClientRecordRepository()
        var copy = makeService(name: "Brow design")
        copy.position = 1
        await repository.save(makeService(name: "Brow design"))
        await repository.save(copy)
        let suite = "duplicates-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite) ?? .standard
        let model = ServicesViewModel(
            repository: repository, locale: Locale(identifier: "en_US"), merger: repository,
            keptDuplicates: KeptDuplicates(defaults: defaults)
        )
        await model.loadAsync()
        return World(model: model, repository: repository, defaults: defaults, suite: suite)
    }

    @Test("Merge leaves one service on the list, and nothing more is offered")
    func merge() async throws {
        let world = try await makeWorld()
        let (model, repository) = (world.model, world.repository)
        defer { UserDefaults.standard.removePersistentDomain(forName: world.suite) }
        #expect(model.duplicateGroups.count == 1)
        #expect(model.duplicateNames == "Brow design")

        await model.mergeDuplicatesAsync()

        #expect(model.services.count == 1)
        #expect(await repository.services().count == 1)
        #expect(model.duplicateGroups.isEmpty)
    }

    @Test("Keep both is remembered, and a third copy asks again")
    func keepBoth() async throws {
        let world = try await makeWorld()
        let (model, repository, defaults) = (world.model, world.repository, world.defaults)
        defer { UserDefaults.standard.removePersistentDomain(forName: world.suite) }

        model.keepDuplicates()

        #expect(model.duplicateGroups.isEmpty)
        let reopened = ServicesViewModel(repository: repository, merger: repository,
                                         keptDuplicates: KeptDuplicates(defaults: defaults))
        await reopened.loadAsync()
        #expect(reopened.duplicateGroups.isEmpty)
        #expect(reopened.services.count == 2, "nothing merged without her yes")

        var third = makeService(name: "brow design")
        third.position = 2
        await repository.save(third)
        await reopened.loadAsync()
        #expect(reopened.duplicateGroups.count == 1)
    }

    @Test("Without a place to merge, nothing is offered")
    func noMerger() async throws {
        let repository = InMemoryClientRecordRepository()
        await repository.save(makeService(name: "Brow design"))
        await repository.save(makeService(name: "Brow design"))
        let model = ServicesViewModel(repository: repository)
        await model.loadAsync()
        #expect(model.duplicateGroups.isEmpty)
    }
}
