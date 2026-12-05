//
//  SavedAnswersViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// How many visits use an option (8L): a word added while the list is open may already be in her records.
@MainActor
@Suite("SavedAnswersViewModel")
struct SavedAnswersViewModelTests {
    @Test("An option added after the counts were read is counted once they are read again")
    func addedOptionIsCounted() async throws {
        let repository = InMemoryClientRecordRepository(clock: { TestClock.now })
        let client = Client(name: "Ana Prado", createdAt: TestClock.now)
        _ = try await repository.save(client)
        try await repository.save(TreatmentRecord(
            clientID: client.id, serviceName: "Glow Facial", createdAt: TestClock.now, technique: "Extração, LED"
        ))
        let vault = VaultService(repository: repository)
        let list = SavedAnswerList.saved(.technique)
        let viewModel = SavedAnswersViewModel(
            profile: ProfileService(vault: vault), options: OptionCatalogService(vault: vault, now: { TestClock.now }),
            catalog: ProfessionCatalog(localization: "en", status: "needs_review", entries: []),
            records: repository, now: { TestClock.now }
        )
        await viewModel.loadUsage(of: list)
        #expect(await viewModel.add("Extração", to: list))
        #expect(viewModel.uses(of: "Extração") == nil)

        await viewModel.loadUsage(of: list)

        #expect(viewModel.uses(of: "Extração") == 1)
    }
}
