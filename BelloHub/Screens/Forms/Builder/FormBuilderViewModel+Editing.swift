//
//  FormBuilderViewModel+Editing.swift
//  BelloHub
//

import Foundation

/// Her questions and the result by points.
extension FormBuilderViewModel {
    // MARK: - Questions

    func addQuestion() {
        guard canAddQuestion, !isReadOnly else { return }
        let blank = CustomFormRules.withKind(.singleChoice, CustomFormQuestion(text: "", kind: .text))
        editedQuestion = QuestionEdit(question: blank, original: blank, number: nil)
    }

    /// A tile or the Add menu: a question opens on one choice, photos and files open their request, a section and a
    /// signature open the question's editor on their words (D225).
    func add(_ item: FormItemKind) {
        guard item != .question else {
            addQuestion()
            return
        }
        guard !isReadOnly, let new = FormItemRules.newItem(item, in: draft.questions) else { return }
        editedQuestion = QuestionEdit(question: new, original: new, number: nil)
    }

    /// Duplicate, only while the copy still fits: a request's copy counts its photos or files again.
    func canDuplicate(_ question: CustomFormQuestion) -> Bool {
        canAddQuestion && FormRequestRules.canAdd(FormRequestRules.itemCount(of: question), to: draft.questions)
    }

    /// Whether the tile or menu item of this kind still adds something (`FormItemRules`: the server's caps).
    func canAdd(_ item: FormItemKind) -> Bool {
        FormItemRules.canAdd(item, to: draft.questions)
    }

    /// The counts a request's stepper offers, the rest of the form counted.
    func requestCounts(for edit: QuestionEdit) -> ClosedRange<Int> {
        FormRequestLimits.counts(for: edit.question.kind, in: draft.questions, editing: edit.question.id)
            ?? 1...1
    }

    /// "Next question" is offered while the form has room for the one being written and one more.
    func offersNextQuestion(for edit: QuestionEdit) -> Bool {
        !isReadOnly && FormBuilderRules.offersNextQuestion(savedCount: draft.questions.count, isNew: edit.number == nil)
    }

    /// "Next question": keeps this one and opens a new blank one in its place (D188, B4).
    func saveAndNext(_ question: CustomFormQuestion) {
        save(question)
        addQuestion()
    }

    func edit(_ question: CustomFormQuestion) {
        guard let index = draft.questions.firstIndex(where: { $0.id == question.id }) else { return }
        editedQuestion = QuestionEdit(question: question, original: question, number: index + 1)
    }

    func save(_ question: CustomFormQuestion) {
        openQuestion = nil
        if let index = draft.questions.firstIndex(where: { $0.id == question.id }) {
            draft.questions[index] = question
        } else if canAddQuestion {
            draft.questions.append(question)
        }
        changed()
    }

    func deleteQuestion(_ id: UUID) {
        openQuestion = nil
        draft.questions.removeAll { $0.id == id }
        changed()
        toasts?.show(String(interface: LocalizedStringResource("formQuestion.deleted")))
    }

    func duplicateQuestion(_ id: UUID) {
        draft = CustomFormRules.duplicatingQuestion(id, in: draft)
        changed()
    }

    func moveQuestions(_ offsets: IndexSet, to destination: Int) {
        guard !isReadOnly else { return }
        draft = CustomFormRules.movingQuestions(draft, from: offsets, to: destination)
        changed()
    }

    /// "Use a template" on an empty form: the template's questions and points, under the name she already wrote.
    func use(_ template: FormTemplate) {
        let copy = forms.draft(from: template)
        let written = draft.title.trimmingCharacters(in: .whitespacesAndNewlines)
        if written.isEmpty { draft.title = copy.title }
        if draft.details.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { draft.details = copy.details }
        draft.questions = copy.questions
        draft.scoresPoints = copy.scoresPoints
        draft.indicators = copy.indicators
        changed()
    }

    // MARK: - Points

    func setScoresPoints(_ isOn: Bool) {
        let name = String(interface: LocalizedStringResource("formIndicator.defaultName"))
        draft = isOn
            ? CustomFormRules.enablingPoints(draft, firstIndicatorName: name)
            : CustomFormRules.disablingPoints(draft)
        changed()
    }

    /// From an indicator's sheet: her indicators and values stay for when she turns it on again.
    func turnOffPoints() {
        openIndicator = nil
        setScoresPoints(false)
    }

    func addIndicator() {
        guard canAddIndicator else { return }
        let blank = FormIndicator(name: "")
        editedIndicator = IndicatorEdit(indicator: blank, original: blank, isNew: true)
    }

    func edit(_ indicator: FormIndicator) {
        editedIndicator = IndicatorEdit(indicator: indicator, original: indicator, isNew: false)
    }

    func save(_ indicator: FormIndicator) {
        openIndicator = nil
        draft = CustomFormRules.replacingIndicator(indicator, in: draft)
        changed()
    }

    func deleteIndicator(_ id: UUID) {
        openIndicator = nil
        draft = CustomFormRules.removingIndicator(id, from: draft)
        changed()
        toasts?.show(String(interface: LocalizedStringResource("formIndicator.deleted")))
    }
}
