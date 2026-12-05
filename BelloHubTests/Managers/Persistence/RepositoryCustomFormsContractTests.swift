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

    @Test("A form never sent is deleted with its versions and its draft; other forms stay",
          arguments: RepositoryFlavor.allCases)
    func deletes(flavor: RepositoryFlavor) async throws {
        let (repository, _) = try fixture.seeded(flavor)
        try await repository.save(makeSkinForm(version: 1))
        try await repository.save(makeSkinForm(version: 2))
        let other = CustomForm(formID: makeID(2), title: "Other", createdAt: formsNow)
        try await repository.save(other)
        for form in [makeSkinForm(), other] {
            try await repository.save(CustomFormDraft(
                form: form, baseVersion: 1, openQuestion: nil, openIndicator: nil, updatedAt: formsNow
            ))
        }
        try await repository.deleteCustomForm(formID: makeID(1))
        try await repository.deleteCustomForm(formID: makeID(1))
        #expect(try await repository.customForms() == [other])
        #expect(try await repository.customFormDrafts().map(\.id) == [makeID(2)])
    }

    @Test("A form that was used, has a link or an answer is never deleted", arguments: RepositoryFlavor.allCases)
    func keepsWhatWasSent(flavor: RepositoryFlavor) async throws {
        let (repository, _) = try fixture.seeded(flavor)
        try await repository.save(makeSkinForm(usedAt: formsNow))
        let linked = CustomForm(formID: makeID(2), title: "Linked", createdAt: formsNow)
        let answered = CustomForm(formID: makeID(3), title: "Answered", createdAt: formsNow)
        try await repository.save(linked)
        try await repository.save(answered)
        try await repository.save(makeFormLink(target: .custom(formID: makeID(2), version: 1)))
        _ = try await repository.importFormResponse(makeFormResponse(formID: makeID(3)))
        for formID in [makeID(1), makeID(2), makeID(3)] {
            await #expect(throws: FormTemplateError.inUse) { try await repository.deleteCustomForm(formID: formID) }
        }
        #expect(try await repository.customForms().count == 3)
    }

    @Test("Wiping the vault removes her forms", arguments: RepositoryFlavor.allCases)
    func wipe(flavor: RepositoryFlavor) async throws {
        let (repository, _) = try fixture.seeded(flavor)
        try await repository.save(makeSkinForm())
        try await repository.wipeEverything(.accountDeleted)
        #expect(try await repository.customForms().isEmpty)
    }
}
