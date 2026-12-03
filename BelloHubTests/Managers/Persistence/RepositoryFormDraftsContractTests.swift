//
//  RepositoryFormDraftsContractTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("Repository contract: form drafts", .serialized)
struct RepositoryFormDraftsContractTests {
    private let clock = MutableClock()

    private func makeDraft(_ id: Int = 90, title: String = "Skin", at date: Date = formsNow) -> CustomFormDraft {
        CustomFormDraft(
            form: CustomForm(formID: makeID(id), title: title, questions: [makeQuestion(10)], createdAt: formsNow),
            baseVersion: nil,
            openQuestion: .init(question: makeQuestion(20, text: "Half"), number: nil),
            openIndicator: nil, updatedAt: date
        )
    }

    @Test("One draft per form, kept whole, replaced in place and removed", arguments: RepositoryFlavor.allCases)
    func keeps(flavor: RepositoryFlavor) async throws {
        let repository = try flavor.make(clock: clock)
        try await repository.save(makeDraft())
        try await repository.save(makeDraft(91, title: "Other"))
        let changed = makeDraft(title: "Skin check", at: formsNow.addingTimeInterval(5))
        try await repository.save(changed)
        let stored = try await repository.customFormDrafts()
        #expect(stored.count == 2 && stored.contains(changed))

        try await repository.deleteCustomFormDraft(formID: makeID(90))
        try await repository.deleteCustomFormDraft(formID: makeID(90))
        #expect(try await repository.customFormDrafts().map(\.id) == [makeID(91)])
    }

    @Test("A draft is never one of her forms, and removing it leaves the saved form alone",
          arguments: RepositoryFlavor.allCases)
    func apart(flavor: RepositoryFlavor) async throws {
        let repository = try flavor.make(clock: clock)
        try await repository.save(makeDraft())
        #expect(try await repository.customForms().isEmpty)
        try await repository.save(makeSkinForm())
        try await repository.save(makeDraft(1, title: "Changed"))
        try await repository.deleteCustomFormDraft(formID: makeID(1))
        #expect(try await repository.customForms().map(\.title) == ["Skin follow-up"])
    }

    @Test("Deleting all her data removes the drafts too", arguments: RepositoryFlavor.allCases)
    func wiped(flavor: RepositoryFlavor) async throws {
        let repository = try flavor.make(clock: clock)
        try await repository.save(makeDraft())
        try await repository.wipeEverything(.accountDeleted)
        #expect(try await repository.customFormDrafts().isEmpty)
    }
}
