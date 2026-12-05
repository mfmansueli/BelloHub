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
    private func makeService(
        repository: InMemoryClientRecordRepository = InMemoryClientRecordRepository(),
        hasPro: Bool = true
    ) -> FormsService {
        FormsService(repository: repository, access: { FormsAccess(hasPro: hasPro) }, now: { formsNow })
    }

    @Test("A new form is saved as version 1 and listed")
    func create() async throws {
        let service = makeService()
        try await service.load()
        #expect(service.hasLoaded)
        #expect(service.forms.isEmpty)
        let outcome = try await service.save(makeSkinForm())
        #expect(outcome == .created(makeSkinForm()))
        #expect(service.forms.map(\.formID) == [makeID(1)])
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
        await #expect(throws: FormsServiceError.invalid([.noTitle, .noQuestions])) {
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

    @Test("A version her other iPhone saved meanwhile is never replaced by a draft begun before it")
    func savedMeanwhile() async throws {
        let repository = InMemoryClientRecordRepository()
        let service = makeService(repository: repository)
        try await service.save(makeSkinForm())
        var theirs = makeSkinForm(version: 2)
        theirs.title = "Written on the other iPhone"
        try await repository.save(theirs)
        var draft = makeSkinForm()
        draft.title = "Written here"
        let outcome = try await service.save(draft, basedOn: 1)
        #expect(outcome.form.version == 3)
        let stored = await repository.customForms()
        #expect(stored.map(\.version) == [1, 2, 3] && stored[1] == theirs)
    }

    @Test("Sending, archiving or saving starts from what her other iPhone left in the vault")
    func freshBeforeWriting() async throws {
        let repository = InMemoryClientRecordRepository()
        let service = makeService(repository: repository)
        try await service.save(makeSkinForm())
        var corrected = makeSkinForm()
        corrected.title = "Corrected there"
        try await repository.save(corrected)
        #expect(try await service.markUsed(formID: makeID(1), version: 1).title == "Corrected there")
        try await repository.save(CustomFormRules.archived(makeSkinForm(usedAt: formsNow), at: formsNow))
        var draft = makeSkinForm()
        draft.questions.removeLast()
        #expect(try await service.save(draft, basedOn: 1).form.isArchived)
        #expect(service.active.isEmpty)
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

    @Test("Archiving leaves the list and the send sheet's forms, keeps the version, and bringing back undoes it")
    func archive() async throws {
        let service = makeService()
        try await service.save(makeSkinForm())
        try await service.setArchived(true, formID: makeID(1))
        #expect(service.active.isEmpty && service.archived.map(\.formID) == [makeID(1)])
        #expect(service.form(makeID(1))?.version == 1)
        try await service.setArchived(false, formID: makeID(1))
        #expect(service.active.count == 1 && service.archived.isEmpty)
    }

    @Test("A form never sent is deleted with its draft, on any plan; one sent from another iPhone is refused")
    func delete() async throws {
        let repository = InMemoryClientRecordRepository()
        try await repository.save(makeSkinForm())
        let service = makeService(repository: repository, hasPro: false)
        try await service.load()
        try await service.keep(CustomFormDraft(
            form: makeSkinForm(), baseVersion: 1, openQuestion: nil, openIndicator: nil, updatedAt: formsNow
        ))
        try await repository.save(makeSkinForm(usedAt: formsNow))
        await #expect(throws: FormTemplateError.inUse) { try await service.delete(formID: makeID(1)) }
        #expect(service.forms.count == 1 && service.drafts.count == 1)

        let other = CustomForm(formID: makeID(2), title: "Other", createdAt: formsNow)
        try await repository.save(other)
        try await service.delete(formID: makeID(2))
        #expect(service.forms.map(\.formID) == [makeID(1)])
    }

    @Test("Two callers share one reading; a sign-out during it brings nothing back for the next account")
    func sharedReading() async throws {
        let repository = InMemoryClientRecordRepository()
        try await repository.save(makeSkinForm())
        let service = makeService(repository: repository)
        let first = Task.immediate { try await service.load() }
        try await service.load()
        #expect(service.hasLoaded && service.forms.count == 1, "the second caller has the forms too")
        try await first.value

        let leaving = Task.immediate { try await service.load() }
        service.clear()
        try await leaving.value
        #expect(service.forms.isEmpty && !service.hasLoaded)
    }

    @Test("A duplicate takes the next free name among her forms and drafts")
    func duplicate() async throws {
        let service = makeService()
        try await service.save(makeSkinForm())
        let first = service.duplicateDraft(of: makeSkinForm())
        #expect(first.title == "Skin follow-up 2")
        try await service.keep(CustomFormDraft(
            form: first, baseVersion: nil, openQuestion: nil, openIndicator: nil, updatedAt: formsNow
        ))
        #expect(service.duplicateDraft(of: makeSkinForm()).title == "Skin follow-up 3")
        #expect(service.forms.count == 1, "a draft is not a form")
    }
}
