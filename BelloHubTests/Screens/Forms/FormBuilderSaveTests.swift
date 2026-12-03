//
//  FormBuilderSaveTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Saving in the builder: what she goes on writing meanwhile, and a form her other iPhone changed since her draft.
@MainActor
@Suite("Form builder save")
struct FormBuilderSaveTests {
    private let repository = InMemoryClientRecordRepository()

    private func makeService() -> FormsService {
        FormsService(repository: repository, access: { FormsAccess(hasPro: true) }, now: { formsNow })
    }

    private func makeBuilder(
        _ form: CustomForm, forms: FormsService, offersSend: Bool = false
    ) -> FormBuilderViewModel {
        FormBuilderViewModel(
            draft: form, offersSend: offersSend, forms: forms, autosaveDelay: .milliseconds(1), now: { formsNow }
        )
    }

    @Test("A title typed while the form is being saved is saved too, as the same new form")
    func typedDuringTheSave() async throws {
        let told = FormsService.SaveOutcome.created(makeSkinForm()).followed(by: .updated(makeSkinForm()))
        #expect(told == .created(makeSkinForm()), "two saves are told as one new form")
        let forms = makeService()
        let builder = makeBuilder(makeSkinForm(), forms: forms, offersSend: true)
        let saving = Task.immediate { await builder.saveNow() }
        #expect(builder.isSaving)
        builder.draft.title = "Skin check"
        await saving.value
        #expect(builder.savedForm?.title == "Skin check" && builder.draft.title == "Skin check")
        let stored = await repository.customForms()
        #expect(stored.map(\.title) == ["Skin check"] && stored.map(\.version) == [1])
    }

    @Test("A title emptied while the form is being saved stops there: what was saved stays, and the field says it")
    func emptiedDuringTheSave() async throws {
        let forms = makeService()
        let builder = makeBuilder(makeSkinForm(), forms: forms)
        let saving = Task.immediate { await builder.saveNow() }
        builder.draft.title = " "
        await saving.value
        #expect(builder.hasTitleIssue && !builder.didSave && !builder.isNew)
        #expect(await repository.customForms().map(\.title) == ["Skin follow-up"])
    }

    @Test("A draft begun before her other iPhone saved a version becomes the next one, and the builder says so")
    func draftBehind() async throws {
        let forms = makeService()
        try await forms.save(makeSkinForm())
        var kept = makeSkinForm()
        kept.title = "Written here"
        await repository.save(CustomFormDraft(
            form: kept, baseVersion: 1, openQuestion: nil, openIndicator: nil, updatedAt: formsNow
        ))
        let theirs = makeSkinForm(version: 2)
        try await repository.save(theirs)
        try await forms.load()
        let builder = makeBuilder(makeSkinForm(), forms: forms)
        #expect(builder.createsVersion && builder.nextVersion == 3)
        builder.draft.details = "More"
        await builder.keepNow()
        #expect(await repository.customFormDrafts().map(\.baseVersion) == [1], "keeping the draft does not hide it")
        await builder.saveNow()
        #expect(builder.didSave)
        let stored = await repository.customForms()
        #expect(stored.map(\.version) == [1, 2, 3] && stored[1] == theirs && stored[2].title == "Written here")
    }

    @Test("A draft left behind by a save that could not remove it makes no version")
    func draftLeftBehind() async throws {
        let forms = makeService()
        try await forms.save(makeSkinForm())
        await repository.save(CustomFormDraft(
            form: makeSkinForm(), baseVersion: nil, openQuestion: nil, openIndicator: nil, updatedAt: formsNow
        ))
        try await forms.load()
        let builder = makeBuilder(makeSkinForm(), forms: forms)
        builder.draft.title = "Skin check"
        #expect(!builder.createsVersion)
        await builder.saveNow()
        #expect(await repository.customForms().map(\.version) == [1])
    }
}
