//
//  FormBuilderViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("FormBuilderViewModel")
struct FormBuilderViewModelTests {
    private func makeService(
        hasPro: Bool = true, repository: InMemoryClientRecordRepository = InMemoryClientRecordRepository()
    ) -> FormsService {
        FormsService(repository: repository, access: { FormsAccess(hasPro: hasPro) }, now: { formsNow })
    }

    @Test("A new form with no title shows what to fix and stores nothing")
    func titleNeeded() async {
        let forms = makeService()
        let viewModel = FormBuilderViewModel(draft: CustomForm(title: "", createdAt: formsNow), forms: forms)
        #expect(viewModel.isNew)
        #expect(!viewModel.hasTitleIssue)
        await viewModel.saveNow()
        #expect(viewModel.hasTitleIssue)
        #expect(!viewModel.didSave)
        #expect(forms.forms.isEmpty)
    }

    @Test("Saving a new form stores it and closes the builder")
    func saveNew() async {
        let forms = makeService()
        var saved: CustomForm?
        let viewModel = FormBuilderViewModel(draft: makeSkinForm(), forms: forms, onSaved: { saved = $0 })
        await viewModel.saveNow()
        #expect(viewModel.didSave)
        #expect(!viewModel.isNew)
        #expect(saved?.formID == makeID(1))
        #expect(forms.forms.count == 1)
    }

    @Test("A saved form opens read-only without Pro, and Save asks for Pro")
    func readOnly() async throws {
        let repository = InMemoryClientRecordRepository()
        try await repository.save(makeSkinForm())
        let forms = makeService(hasPro: false, repository: repository)
        try await forms.load()
        let viewModel = FormBuilderViewModel(draft: makeSkinForm(), forms: forms)
        #expect(viewModel.isReadOnly)
        viewModel.addQuestion()
        #expect(viewModel.editedQuestion == nil)
        await viewModel.saveNow()
        #expect(viewModel.showsPro)
        #expect(!viewModel.didSave)
    }

    @Test("Changing the questions of a sent form says it saves the next version, then saves it")
    func nextVersion() async throws {
        let repository = InMemoryClientRecordRepository()
        try await repository.save(makeSkinForm(usedAt: formsNow))
        let forms = makeService(repository: repository)
        try await forms.load()
        let viewModel = FormBuilderViewModel(draft: makeSkinForm(), forms: forms)
        #expect(!viewModel.createsVersion)
        viewModel.draft.title = "Skin check"
        #expect(!viewModel.createsVersion)
        viewModel.deleteQuestion(makeID(50))
        #expect(viewModel.createsVersion)
        #expect(viewModel.nextVersion == 2)
        await viewModel.saveNow()
        #expect(forms.form(makeID(1))?.version == 2)
        #expect(forms.version(1, of: makeID(1))?.questions.count == 5)
    }

    @Test("Questions are added, replaced and deleted in the draft")
    func questions() throws {
        let viewModel = FormBuilderViewModel(draft: CustomForm(title: "New", createdAt: formsNow), forms: makeService())
        viewModel.addQuestion()
        let edit = try #require(viewModel.editedQuestion)
        #expect(edit.number == nil)
        #expect(edit.question.kind == .singleChoice && edit.question.options.count == 2)
        var question = edit.question
        question.text = "How has your skin felt?"
        viewModel.save(question)
        #expect(viewModel.draft.questions.count == 1)
        question.isRequired = false
        viewModel.save(question)
        #expect(viewModel.draft.questions.map(\.isRequired) == [false])
        viewModel.edit(question)
        #expect(viewModel.editedQuestion?.number == 1)
        #expect(viewModel.hasChanges)
        viewModel.deleteQuestion(question.id)
        #expect(viewModel.draft.questions.isEmpty)
    }

    @Test("Result by points starts with one indicator and keeps it when turned off and on")
    func points() throws {
        let viewModel = FormBuilderViewModel(draft: CustomForm(title: "New", createdAt: formsNow), forms: makeService())
        viewModel.setScoresPoints(true)
        let first = try #require(viewModel.draft.indicators.first)
        #expect(viewModel.draft.indicators.count == 1)
        #expect(!viewModel.canRemoveIndicator)
        viewModel.setScoresPoints(false)
        viewModel.setScoresPoints(true)
        #expect(viewModel.draft.indicators.map(\.id) == [first.id])
        viewModel.addIndicator()
        #expect(viewModel.editedIndicator?.isNew == true)
        viewModel.save(FormIndicator(id: hydrationID, name: "Hydration"))
        #expect(viewModel.canRemoveIndicator)
        viewModel.deleteIndicator(hydrationID)
        #expect(viewModel.draft.indicators.map(\.id) == [first.id])
    }
}
