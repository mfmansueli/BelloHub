//
//  RepositoryCustomFormsContractTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("Repository contract: her own forms", .serialized)
struct RepositoryCustomFormsContractTests {
    private let fixture = ContractFixture()

    @Test("Versions round-trip whole, each its own record", arguments: RepositoryFlavor.allCases)
    func roundTrip(flavor: RepositoryFlavor) async throws {
        let (repository, _) = try fixture.seeded(flavor)
        #expect(try await repository.customForms().isEmpty)
        try await repository.save(makeSkinForm(version: 2))
        try await repository.save(makeSkinForm(version: 1, usedAt: formsNow))
        let stored = try await repository.customForms()
        #expect(stored == [makeSkinForm(version: 1, usedAt: formsNow), makeSkinForm(version: 2)])
        #expect(CustomFormRules.currentVersions(of: stored).map(\.version) == [2])
    }

    @Test("An unused version is rewritten in place", arguments: RepositoryFlavor.allCases)
    func unusedIsEditable(flavor: RepositoryFlavor) async throws {
        let (repository, _) = try fixture.seeded(flavor)
        try await repository.save(makeSkinForm())
        var changed = makeSkinForm()
        changed.questions.removeLast()
        try await repository.save(changed)
        #expect(try await repository.customForms() == [changed])
    }

    @Test("A used version keeps its questions and its use; its title may change", arguments: RepositoryFlavor.allCases)
    func usedIsLocked(flavor: RepositoryFlavor) async throws {
        let (repository, _) = try fixture.seeded(flavor)
        let used = makeSkinForm(usedAt: formsNow)
        try await repository.save(used)
        var changed = makeSkinForm()
        changed.questions.removeLast()
        await #expect(throws: FormTemplateError.versionLocked) { try await repository.save(changed) }
        var renamed = makeSkinForm()
        renamed.title = "Renamed"
        try await repository.save(renamed)
        let stored = try await repository.customForms()
        #expect(stored.map(\.title) == ["Renamed"])
        #expect(stored.first?.usedAt == formsNow)
        #expect(stored.first?.questions == used.questions)
    }

    @Test("Wiping the vault removes her forms", arguments: RepositoryFlavor.allCases)
    func wipe(flavor: RepositoryFlavor) async throws {
        let (repository, _) = try fixture.seeded(flavor)
        try await repository.save(makeSkinForm())
        try await repository.wipeEverything(.accountDeleted)
        #expect(try await repository.customForms().isEmpty)
    }
}
