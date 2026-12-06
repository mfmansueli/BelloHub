//
//  FormBuilderViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The builder of one of her forms (FORMS-A): title, description, questions, the optional result by points
/// (indicators and their ranges) and saving. Everything she writes is kept as a draft a moment later, apart from her
/// forms, so closing never asks and nothing is lost when the app closes; saving makes it a form. Saving goes through
/// FormsService, which needs Pro and keeps versions: a change to the questions of a form already sent saves the next
/// version (D131), and the builder says so first. Without Pro a saved form opens read-only (D121).
@MainActor
@Observable
final class FormBuilderViewModel {
    /// A question open in its editor. Number is nil for a new one.
    struct QuestionEdit: Identifiable {
        let question: CustomFormQuestion
        /// The question as it is in the form, to tell what she changed; a blank one for a new question.
        let original: CustomFormQuestion
        let number: Int?
        var id: UUID { question.id }
    }

    /// An indicator open in its editor.
    struct IndicatorEdit: Identifiable {
        let indicator: FormIndicator
        let original: FormIndicator
        let isNew: Bool
        var id: UUID { indicator.id }
    }

    var draft: CustomForm
    /// The stored current version, nil until the form is first saved.
    private(set) var stored: CustomForm?
    /// The saved version the draft was begun on, nil for a form never saved. Older than `stored` when another iPhone
    /// saved a version meanwhile: saving then makes the next one.
    private(set) var baseVersion: Int?
    private(set) var isSaving = false
    private(set) var errorMessage: String?
    /// Set when she tried to save with something missing, so the fields show what to fix only then.
    private(set) var showsIssues = false
    /// Set by a save, so the screen closes.
    private(set) var didSave = false
    /// The new form just saved, when the builder offers to send it next.
    private(set) var savedForm: CustomForm?
    /// Whether what she wrote is kept, as the line under the title says.
    var autosave = AutosaveState.idle
    /// The draft she is in comes from another form ("Duplicate"): the builder says it is a copy.
    let isCopy: Bool
    /// The client whose send waits for this form.
    let returnsTo: String?
    var editedQuestion: QuestionEdit? { didSet { openEditorChanged() } }
    var editedIndicator: IndicatorEdit? { didSet { openEditorChanged() } }
    var showsOrder = false
    var showsTest = false
    var showsPro = false
    /// The suggestions of her professions for photo and file requests, read by the screen once it opens.
    var requestSuggestions = FormRequestSuggestions()

    /// What is open in an editor right now, so a relaunch opens it again as she left it.
    @ObservationIgnored var openQuestion: CustomFormDraft.OpenQuestion?
    @ObservationIgnored var openIndicator: CustomFormDraft.OpenIndicator?
    @ObservationIgnored var resumed: CustomFormDraft?
    @ObservationIgnored var autosaveTask: Task<Void, Never>?
    @ObservationIgnored var runningKeep: Task<Bool, Never>?
    @ObservationIgnored var didClose = false
    private let offersSend: Bool
    let initial: CustomForm
    let forms: FormsService
    private let responses: FormResponseService?
    private let links: FormLinkService?
    let toasts: ToastService?
    let autosaveDelay: Duration
    let now: @Sendable () -> Date
    private let onSaved: ((CustomForm) -> Void)?

    init(
        draft: CustomForm, isCopy: Bool = false, returnsTo: String? = nil, offersSend: Bool = false,
        forms: FormsService,
        responses: FormResponseService? = nil, links: FormLinkService? = nil, toasts: ToastService? = nil,
        autosaveDelay: Duration = .milliseconds(800), now: @escaping @Sendable () -> Date = { Date() },
        onSaved: ((CustomForm) -> Void)? = nil
    ) {
        let stored = forms.form(draft.formID)
        let kept = forms.draft(for: draft.formID)
        let base = stored ?? draft
        self.stored = stored
        // What she had not saved wins over the saved form: it is where she stopped.
        self.draft = kept?.form ?? base
        // A draft already kept is compared with an empty form, so it stays kept even when she changes nothing now.
        let untouched = CustomForm(formID: base.formID, title: "", createdAt: base.createdAt)
        initial = stored ?? (kept == nil && !isCopy ? base : untouched)
        resumed = kept
        // A draft that says what the saved form says (its removal failed after the save) is of that version.
        let isBehind = kept.map { CustomFormRules.differs($0.form, from: base) } ?? false
        baseVersion = isBehind ? kept?.baseVersion : stored?.version
        self.isCopy = isCopy
        self.returnsTo = returnsTo
        self.offersSend = offersSend
        self.forms = forms
        self.responses = responses
        self.links = links
        self.toasts = toasts
        self.autosaveDelay = autosaveDelay
        self.now = now
        self.onSaved = onSaved
        if let kept { autosave = .saved(kept.updatedAt) }
    }

    // MARK: - State

    var isNew: Bool { stored == nil }
    /// A saved form without Pro: everything shows, nothing changes.
    var isReadOnly: Bool { !isNew && !forms.currentAccess.canEdit }
    var hasChanges: Bool { CustomFormRules.differs(draft, from: initial) }
    var createsVersion: Bool {
        stored.map { CustomFormRules.editCreatesVersion($0, to: draft, basedOn: baseVersion ?? 0) } ?? false
    }
    /// A saved form already sent: the note on top says what saving does to what is out there.
    var isUsed: Bool { stored?.isUsed ?? false }
    var nextVersion: Int { (stored?.version ?? 0) + 1 }
    /// Nil when the answers could not be counted.
    var responseCount: Int? { responses?.count(for: draft.formID) }
    /// Links still open on the version she is editing.
    var openLinkCount: Int {
        guard let links else { return 0 }
        return links.links(ofForm: draft.formID).count { links.state(of: $0).isOpen }
    }
    var canAddQuestion: Bool { draft.questions.count < CustomFormRules.maxQuestions }
    var canAddIndicator: Bool { draft.indicators.count < CustomFormRules.maxIndicators }
    var canRemoveIndicator: Bool { CustomFormRules.canRemoveIndicator(from: draft) }
    var canReorder: Bool { draft.questions.count > 1 && !isReadOnly }
    /// The form as a client would get it, for Test.
    var testedForm: CustomForm { CustomFormRules.cleaned(draft) }
    /// A form with no question yet: the builder offers the three things she can ask for, with no warning (D188, B1).
    var needsFirstQuestion: Bool { draft.questions.isEmpty && !isReadOnly }
    /// "At least one question", only after she tried to save a form with none (D188, B5).
    var showsEmptyWarning: Bool {
        FormBuilderRules.showsEmptyWarning(questionCount: draft.questions.count, triedToFinish: showsIssues)
    }
    var canTest: Bool { !draft.questions.isEmpty }
    /// Save is always at hand: on an empty form it says what is missing instead of being a dead button.
    var canSave: Bool { true }

    /// The unreachable ranges always show (they come from points she changes elsewhere); the rest only after Save.
    var issues: [FormIssue] {
        let all = CustomFormRules.saveIssues(CustomFormRules.cleaned(draft))
        guard !showsIssues else { return all }
        return all.filter { issue in
            if case .indicator(_, .unreachableRange) = issue { true } else { false }
        }
    }

    var hasTitleIssue: Bool { issues.contains(.noTitle) }

    /// What stops the whole form, said over it at once: a duplicated request can pass the 10 photos and files before
    /// she saves, so these never wait for Save.
    var formIssues: [FormIssue] {
        CustomFormRules.saveIssues(CustomFormRules.cleaned(draft)).filter { FormsWording.formIssue($0) != nil }
    }

    func hasIssue(question id: UUID) -> Bool {
        issues.contains { issue in
            if case .question(let questionID, _) = issue { questionID == id } else { false }
        }
    }

    func problem(ofIndicator id: UUID) -> FormIssue.IndicatorProblem? {
        for case .indicator(let indicatorID, let problem) in issues where indicatorID == id { return problem }
        return nil
    }

    func maxPoints(for indicator: FormIndicator) -> Int {
        FormScoring.maxPoints(for: indicator.id, in: draft.questions)
    }

    /// Said while nothing has to be fixed first.
    func caution(aboutIndicator id: UUID) -> FormIssue.Caution? {
        guard !draft.questions.isEmpty, problem(ofIndicator: id) == nil,
              let indicator = draft.indicator(id) else { return nil }
        return CustomFormRules.caution(about: indicator, in: draft.questions)
    }

    func possiblePoints(for indicator: FormIndicator) -> Set<Int>? {
        FormScoring.possiblePoints(for: indicator.id, in: draft.questions)
    }

    /// Nothing more to keep: it is a form now.
    var isFinished: Bool { didSave || savedForm != nil }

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
        autosaveTask?.cancel()
        _ = await runningKeep?.value
        do {
            let outcome = try await saveWhatSheWrote()
            draft = outcome.form
            if case .created = outcome, offersSend { savedForm = outcome.form } else { didSave = true }
            autosave = .idle
            // The form is saved: its draft must not come back. One that could not be removed equals the form, and the
            // next time the builder opens it is dropped.
            try? await forms.forgetDraft(of: outcome.form.formID)
            announce(outcome)
            onSaved?(outcome.form)
        } catch FormsServiceError.needsPro {
            showsPro = true
        } catch FormsServiceError.invalid {
            showsIssues = true
        } catch {
            errorMessage = String(interface: LocalizedStringResource("formBuilder.error.save"))
        }
    }

    // MARK: - Private

    /// Saves the draft, and again while she went on writing during the save: the form closes with her last words.
    private func saveWhatSheWrote() async throws -> FormsService.SaveOutcome {
        var outcome: FormsService.SaveOutcome?
        while true {
            let sent = draft
            let saved = try await forms.save(sent, basedOn: stored == nil ? nil : baseVersion ?? 0)
            stored = saved.form
            baseVersion = saved.form.version
            let whole = outcome?.followed(by: saved) ?? saved
            if draft == sent { return whole }
            outcome = whole
        }
    }

    /// A new form says so in the saved sheet or in the send she goes back to; an edit says it with a toast.
    private func announce(_ outcome: FormsService.SaveOutcome) {
        if case .created = outcome, offersSend || returnsTo != nil { return }
        toasts?.showOnReturn(FormBuilderRules.savedMessage(outcome))
    }
}
