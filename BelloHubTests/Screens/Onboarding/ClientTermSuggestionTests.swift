//
//  ClientTermSuggestionTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// 12.5: the setup suggests "patients" for injectors and foot care, and the word follows her professions until she
/// picks one herself.
@MainActor
@Suite("ClientTermSuggestion")
struct ClientTermSuggestionTests {
    private func bundled() throws -> ProfessionCatalog {
        try ProfessionCatalog.loadBundled(localization: .en)
    }

    private func makeModel() throws -> OnboardingViewModel {
        let catalog = SetupCatalog(professions: try bundled(), services: makeServiceCatalog())
        return OnboardingViewModel(
            draft: makeDraft(professions: [], name: "Maria"), catalog: catalog,
            profile: ProfileService(vault: VaultService(repository: InMemoryClientRecordRepository())),
            now: { TestClock.now }, onFinished: {}
        )
    }

    @Test("Injectors and foot care suggest patients; the first of her professions that suggests one wins")
    func suggestion() throws {
        let catalog = try bundled()
        #expect(ClientTermSuggestion.make(for: [.injectables], in: catalog)?.term == .patient)
        #expect(ClientTermSuggestion.make(for: [.nail, .footcare], in: catalog)
            == ClientTermSuggestion(term: .patient, profession: .footcare))
        #expect(ClientTermSuggestion.make(for: [.nail, .hair], in: catalog) == nil)
        #expect(ClientTermSuggestion.make(for: [], in: catalog) == nil)
        #expect(ClientTermSuggestion.make(for: [.injectables], in: makeCatalog()) == nil, "an old catalog: none")
    }

    @Test("The word follows her professions, back to clients when the suggesting one goes")
    func follows() throws {
        let model = try makeModel()
        #expect(model.draft.clientTerm == .client && !model.showsClientTerm)
        model.toggle(.nail)
        #expect(model.draft.clientTerm == .client && !model.showsClientTerm)
        model.toggle(.injectables)
        #expect(model.draft.clientTerm == .patient && model.showsClientTerm)
        #expect(model.clientTermSuggestion?.profession == .injectables)
        model.toggle(.injectables)
        #expect(model.draft.clientTerm == .client && !model.showsClientTerm)
    }

    @Test("Once she picks a word it stays, and the line stays so she can change it again")
    func herChoiceStays() throws {
        let model = try makeModel()
        model.toggle(.footcare)
        model.setClientTerm(.client)
        #expect(model.draft.clientTerm == .client && model.draft.clientTermChosen == true)
        model.toggle(.injectables)
        #expect(model.draft.clientTerm == .client)
        model.toggle(.footcare)
        model.toggle(.injectables)
        #expect(model.draft.clientTerm == .client && model.showsClientTerm)
    }

    @Test("The word she ends with is the one the workspace is saved with")
    func savedWithTheWorkspace() throws {
        let model = try makeModel()
        model.toggle(.injectables)
        let built = OnboardingBuilder.build(draft: model.draft, catalog: model.catalog, now: TestClock.now)
        #expect(built.profile.clientTerm == .patient)
    }

    @Test("Progress saved before the suggestion still reads, and follows her professions")
    func oldProgress() throws {
        var draft = makeDraft(professions: [.injectables])
        draft.clientTermChosen = nil
        let data = try JSONEncoder().encode(draft)
        var json = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        json.removeValue(forKey: "clientTermChosen")
        let decoded = try JSONDecoder().decode(
            OnboardingDraft.self, from: try JSONSerialization.data(withJSONObject: json)
        )
        #expect(decoded.clientTermChosen == nil)
        #expect(ClientTermSuggestion.following(decoded, in: try bundled()).clientTerm == .patient)
    }
}
