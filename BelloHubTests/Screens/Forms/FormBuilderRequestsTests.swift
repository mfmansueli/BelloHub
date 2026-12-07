//
//  FormBuilderRequestsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The builder's start and its photo and file requests (D188, B and C): no warning on a blank form until she saves it
/// empty, the three tiles, Next question, and the 10-item limit.
@MainActor
@Suite("FormBuilderViewModel requests")
struct FormBuilderRequestsTests {
    private func makeViewModel(_ form: CustomForm = CustomForm(title: "Before your visit", createdAt: formsNow))
        -> (FormBuilderViewModel, FormsService) {
        let forms = FormsService(
            repository: InMemoryClientRecordRepository(), access: { FormsAccess(hasPro: true) }, now: { formsNow }
        )
        return (FormBuilderViewModel(draft: form, forms: forms), forms)
    }

    @Test("A blank form opens with no warning; saving it empty says so and stores nothing")
    func emptyWarning() async {
        let (viewModel, forms) = makeViewModel()
        #expect(viewModel.needsFirstQuestion && !viewModel.showsEmptyWarning && viewModel.canSave)
        await viewModel.saveNow()
        #expect(viewModel.showsEmptyWarning && forms.forms.isEmpty)
    }

    @Test("The Photos and Files tiles open a request; the Question tile opens a question")
    func tiles() throws {
        let (viewModel, _) = makeViewModel()
        viewModel.add(.photos)
        #expect(viewModel.editedQuestion?.question.kind == .photoRequest)
        viewModel.editedQuestion = nil
        viewModel.add(.files)
        #expect(viewModel.editedQuestion?.question.kind == .fileRequest)
        viewModel.editedQuestion = nil
        viewModel.add(.question)
        let edit = try #require(viewModel.editedQuestion)
        #expect(!edit.question.kind.isRequest && edit.number == nil)
    }

    @Test("Next question keeps the question and opens a new blank one")
    func next() throws {
        let (viewModel, _) = makeViewModel()
        viewModel.add(.question)
        let first = try #require(viewModel.editedQuestion)
        #expect(viewModel.offersNextQuestion(for: first))
        var written = first.question
        written.text = "Any allergies?"
        viewModel.saveAndNext(CustomFormRules.withKind(.text, written))
        #expect(viewModel.draft.questions.map(\.text) == ["Any allergies?"])
        let second = try #require(viewModel.editedQuestion)
        #expect(second.id != first.id && second.question.text.isEmpty && second.number == nil)
    }

    @Test("With 20 photos and files asked, no more requests fit and a request cannot be duplicated")
    func limit() {
        var form = CustomForm(title: "Before your visit", createdAt: formsNow)
        form.questions = [
            CustomFormQuestion(id: makeID(1), text: "Face", kind: .photoRequest, photo: FormPhotoRequest(count: 6)),
            CustomFormQuestion(id: makeID(2), text: "Back", kind: .photoRequest, photo: FormPhotoRequest(count: 6)),
            CustomFormQuestion(id: makeID(4), text: "Neck", kind: .photoRequest, photo: FormPhotoRequest(count: 6)),
            CustomFormQuestion(id: makeID(3), text: "Exams", kind: .fileRequest, file: FormFileRequest(count: 2))
        ]
        let (viewModel, _) = makeViewModel(form)
        #expect(!viewModel.canAdd(.photos) && !viewModel.canAdd(.files) && viewModel.canAdd(.question))
        #expect(!viewModel.canDuplicate(form.questions[0]))
        #expect(viewModel.formIssues.isEmpty)
        viewModel.add(.photos)
        #expect(viewModel.editedQuestion == nil)
        let first = form.questions[0]
        let edit = FormBuilderViewModel.QuestionEdit(question: first, original: first, number: 1)
        #expect(viewModel.requestCounts(for: edit) == 1...6)
    }

    @Test("A duplicated request keeps its purpose and count, and too many items are said over the form")
    func duplicateKeepsRequest() {
        var form = CustomForm(title: "Before your visit", createdAt: formsNow)
        form.questions = [CustomFormQuestion(
            id: makeID(1), text: "Face", kind: .photoRequest, photo: FormPhotoRequest(purpose: .after, count: 6)
        )]
        let copied = CustomFormRules.duplicatingQuestion(makeID(1), in: form)
        let kept = FormPhotoRequest(purpose: .after, count: 6)
        #expect(copied.questions.map(\.photo) == [kept, kept])
        var crowded = copied
        crowded.questions += (0..<2).map { _ in
            CustomFormQuestion(text: "More", kind: .photoRequest, photo: FormPhotoRequest(count: 6))
        }
        let (viewModel, _) = makeViewModel(crowded)
        #expect(viewModel.formIssues == [.tooManyItems])
    }
}
