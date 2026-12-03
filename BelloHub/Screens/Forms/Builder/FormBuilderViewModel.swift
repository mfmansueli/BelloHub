//
//  FormBuilderViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The builder of one of her forms (FORMS-A): title, description, questions, the optional result by points
/// (indicators and their ranges) and saving. Saving goes through FormsService, which needs Pro and keeps versions: a
/// change to the questions of a form already sent saves the next version (D131), and the builder says so before.
/// Without Pro a saved form opens read-only, and Edit opens the Pro sheet (D121).
@MainActor
@Observable
final class FormBuilderViewModel {
    /// A question open in its editor. Number is nil for a new one.
    struct QuestionEdit: Identifiable {
        let question: CustomFormQuestion
        let number: Int?
        var id: UUID { question.id }
    }

    /// An indicator open in its editor.
    struct IndicatorEdit: Identifiable {
        let indicator: FormIndicator
        let isNew: Bool
        var id: UUID { indicator.id }
    }

    var draft: CustomForm
    /// The stored current version, nil until the form is first saved.
    private(set) var stored: CustomForm?
    private(set) var isSaving = false
    private(set) var errorMessage: String?
    /// Set when she tried to save with something missing, so the fields show what to fix only then.
    private(set) var showsIssues = false
    /// Set by a save, so the screen closes.
    private(set) var didSave = false
    var editedQuestion: QuestionEdit?
    var editedIndicator: IndicatorEdit?
    var showsPreview = false
    var showsPro = false

    private let initial: CustomForm
    private let forms: FormsService
    private let responses: FormResponseService?
    private let toasts: ToastService?
    private let onSaved: ((CustomForm) -> Void)?

    init(
        draft: CustomForm, forms: FormsService, responses: FormResponseService? = nil, toasts: ToastService? = nil,
        onSaved: ((CustomForm) -> Void)? = nil
    ) {
        let stored = forms.form(draft.formID)
        self.draft = stored ?? draft
        self.stored = stored
        initial = stored ?? draft
        self.forms = forms
        self.responses = responses
        self.toasts = toasts
        self.onSaved = onSaved
    }

    // MARK: - State

    var isNew: Bool { stored == nil }
    /// A saved form without Pro: everything shows, nothing changes.
    var isReadOnly: Bool { !isNew && !forms.currentAccess.canEdit }
    var hasChanges: Bool { FormBuilderRules.differs(draft, from: stored ?? initial) }
    var createsVersion: Bool { stored.map { CustomFormRules.editCreatesVersion($0, to: draft) } ?? false }
    var nextVersion: Int { (stored?.version ?? 0) + 1 }
    /// Nil when the answers could not be counted.
    var responseCount: Int? { responses?.count(for: draft.formID) }
    var canAddQuestion: Bool { draft.questions.count < CustomFormRules.maxQuestions }
    var canAddIndicator: Bool { draft.indicators.count < CustomFormRules.maxIndicators }
    var canRemoveIndicator: Bool { CustomFormRules.canRemoveIndicator(from: draft) }
    var publicForm: PublicForm { PublicForm(CustomFormRules.cleaned(draft)) }

    var issues: [FormIssue] {
        showsIssues ? CustomFormRules.saveIssues(CustomFormRules.cleaned(draft)) : []
    }

    var hasTitleIssue: Bool { issues.contains(.noTitle) }

    func hasIssue(question id: UUID) -> Bool {
        issues.contains { issue in
            if case .question(let questionID, _) = issue { questionID == id } else { false }
        }
    }

    func hasIssue(indicator id: UUID) -> Bool {
        issues.contains { issue in
            if case .indicator(let indicatorID, _) = issue { indicatorID == id } else { false }
        }
    }

    func maxPoints(for indicator: FormIndicator) -> Int {
        FormScoring.maxPoints(for: indicator.id, in: draft.questions)
    }

    // MARK: - Questions

    func addQuestion() {
        guard canAddQuestion, !isReadOnly else { return }
        let blank = CustomFormRules.withKind(.singleChoice, CustomFormQuestion(text: "", kind: .text))
        editedQuestion = QuestionEdit(question: blank, number: nil)
    }

    func edit(_ question: CustomFormQuestion) {
        guard let index = draft.questions.firstIndex(where: { $0.id == question.id }) else { return }
        editedQuestion = QuestionEdit(question: question, number: index + 1)
    }

    func save(_ question: CustomFormQuestion) {
        if let index = draft.questions.firstIndex(where: { $0.id == question.id }) {
            draft.questions[index] = question
        } else if canAddQuestion {
            draft.questions.append(question)
        }
    }

    func deleteQuestion(_ id: UUID) {
        draft.questions.removeAll { $0.id == id }
        toasts?.show(String(interface: LocalizedStringResource("formQuestion.deleted")))
    }

    // MARK: - Points

    func setScoresPoints(_ isOn: Bool) {
        let name = String(interface: LocalizedStringResource("formIndicator.defaultName"))
        draft = isOn
            ? CustomFormRules.enablingPoints(draft, firstIndicatorName: name)
            : CustomFormRules.disablingPoints(draft)
    }

    func addIndicator() {
        guard canAddIndicator else { return }
        editedIndicator = IndicatorEdit(indicator: FormIndicator(name: ""), isNew: true)
    }

    func edit(_ indicator: FormIndicator) {
        editedIndicator = IndicatorEdit(indicator: indicator, isNew: false)
    }

    func save(_ indicator: FormIndicator) {
        draft = CustomFormRules.replacingIndicator(indicator, in: draft)
    }

    func deleteIndicator(_ id: UUID) {
        draft = CustomFormRules.removingIndicator(id, from: draft)
        toasts?.show(String(interface: LocalizedStringResource("formIndicator.deleted")))
    }

    // MARK: - Saving

    /// Save, or the Pro sheet when the form is read-only. Fire-and-forget for the button.
    func save() {
        Task { await saveNow() }
    }

    func saveNow() async {
        guard !isSaving else { return }
        guard !isReadOnly else {
            showsPro = true
            return
        }
        guard CustomFormRules.saveIssues(CustomFormRules.cleaned(draft)).isEmpty else {
            showsIssues = true
            return
        }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            let outcome = try await forms.save(draft)
            draft = outcome.form
            stored = outcome.form
            toasts?.show(FormBuilderRules.savedMessage(outcome))
            onSaved?(outcome.form)
            didSave = true
        } catch FormsServiceError.needsPro {
            showsPro = true
        } catch FormsServiceError.invalid {
            showsIssues = true
        } catch {
            errorMessage = String(interface: LocalizedStringResource("formBuilder.error.save"))
        }
    }
}
