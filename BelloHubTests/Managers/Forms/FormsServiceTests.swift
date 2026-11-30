//
//  FormsServiceTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("FormsService")
struct FormsServiceTests {
    private struct Counts: FormResponseCounting {
        let counts: [UUID: Int]
        func responseCounts() async throws -> [UUID: Int] { counts }
    }

    private func makeService(
        repository: InMemoryClientRecordRepository = InMemoryClientRecordRepository(),
        hasPro: Bool = true, counts: [UUID: Int] = [:]
    ) -> FormsService {
        FormsService(
            repository: repository, responses: Counts(counts: counts), access: { FormsAccess(hasPro: hasPro) },
            now: { formsNow }
        )
    }

    @Test("A new form is saved as version 1 and listed with its answer count")
    func create() async throws {
        let service = makeService(counts: [makeID(1): 3])
        try await service.load()
        #expect(service.hasLoaded)
        #expect(service.forms.isEmpty)
        let outcome = try await service.save(makeSkinForm())
        #expect(outcome == .created(makeSkinForm()))
        #expect(service.forms.map(\.formID) == [makeID(1)])
        try await service.load()
        #expect(service.responseCount(for: makeID(1)) == 3)
        #expect(service.responseCount(for: makeID(2)) == 0)
    }

    @Test("Saving needs Pro; reading does not")
    func needsPro() async throws {
        let repository = InMemoryClientRecordRepository()
        try await repository.save(makeSkinForm())
        let service = makeService(repository: repository, hasPro: false)
        try await service.load()
        #expect(service.forms.count == 1)
        var draft = makeSkinForm()
        draft.title = "Changed"
        await #expect(throws: FormsServiceError.needsPro) { try await service.save(draft) }
        await #expect(throws: FormsServiceError.needsPro) {
            try await service.save(CustomForm(title: "New", createdAt: formsNow))
        }
    }

    @Test("A form with issues is refused before the vault")
    func invalid() async throws {
        let service = makeService()
        await #expect(throws: FormsServiceError.invalid([.noTitle])) {
            try await service.save(CustomForm(title: " ", createdAt: formsNow))
        }
    }

    @Test("Editing a sent version saves the next one; the old version stays for its answers")
    func newVersion() async throws {
        let service = makeService()
        try await service.save(makeSkinForm())
        try await service.markUsed(formID: makeID(1), version: 1)
        var draft = try #require(service.form(makeID(1)))
        draft.questions.removeLast()
        let outcome = try await service.save(draft)
        #expect(outcome.form.version == 2)
        if case .newVersion = outcome {} else { Issue.record("expected a new version, got \(outcome)") }
        #expect(service.versions(of: makeID(1)).map(\.version) == [1, 2])
        #expect(service.version(1, of: makeID(1))?.questions.count == 5)
        #expect(service.form(makeID(1))?.questions.count == 4)
    }

    @Test("Editing an unsent version updates it; nothing changed saves nothing")
    func inPlace() async throws {
        let service = makeService()
        try await service.save(makeSkinForm())
        var draft = makeSkinForm()
        draft.title = "Skin check"
        let outcome = try await service.save(draft)
        #expect(outcome.form.version == 1)
        #expect(service.form(makeID(1))?.title == "Skin check")
        let again = try await service.save(draft)
        if case .unchanged = again {} else { Issue.record("expected unchanged, got \(again)") }
    }

    @Test("A version another iPhone sent meanwhile makes the edit the next version")
    func lockedMeanwhile() async throws {
        let repository = InMemoryClientRecordRepository()
        let service = makeService(repository: repository)
        try await service.save(makeSkinForm())
        try await repository.save(makeSkinForm(usedAt: formsNow))
        var draft = makeSkinForm()
        draft.questions.removeLast()
        let outcome = try await service.save(draft)
        #expect(outcome.form.version == 2)
        #expect(await repository.customForms().map(\.version) == [1, 2])
    }

    @Test("Marking a version used keeps its first date")
    func markUsed() async throws {
        let service = makeService()
        try await service.save(makeSkinForm())
        let used = try await service.markUsed(formID: makeID(1), version: 1)
        #expect(used.usedAt == formsNow)
        #expect(try await service.markUsed(formID: makeID(1), version: 1) == used)
        await #expect(throws: FormsServiceError.unavailable) {
            try await service.markUsed(formID: makeID(1), version: 7)
        }
    }

    @Test("Templates and drafts come from the library")
    func drafts() {
        let service = makeService()
        let blank = service.blankDraft()
        #expect(blank.questions.isEmpty)
        #expect(blank.createdAt == formsNow)
        let templates = service.templates(for: [.esthetician], localization: .en)
        #expect(!templates.isEmpty)
        guard let first = templates.first else {
            Issue.record("no template for an esthetician")
            return
        }
        let draft = service.draft(from: first)
        #expect(draft.templateKey == first.key)
        #expect(draft.formID != first.form.formID)
    }
}
