//
//  FormImportViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// Her own form, imported (plan section F; forms plan P2, F3b, F3c): the paper she picked behind the door is read on
/// the iPhone, built into questions, and opened straight in the review, which is the editor: the kind is suggested
/// from what was read and changed with the Tipo picker (a form of her questions, Pro; her health form, free; a consent,
/// handed to its own editor, F5c), "Not used" lines turn into items, and "Add" adds what the paper lacks. The picture
/// or file is read in memory and let go (docs/06).
@MainActor
@Observable
final class FormImportViewModel {
    // MARK: - State

    var path: [FormImportRoute] = []
    private(set) var isReading = false
    /// How far the import is (C10), reading then building: the bar above the button says "Reading page 4 of 13 · 18%".
    /// One value for both, each step held at least where the one before was, so the bar never goes back
    /// (`FormImportProgress.held(after:)`). Nil only before the first step and once the work ends.
    private(set) var progress: FormImportProgress?
    private(set) var readError: FormTextReadError?
    private var readTask: Task<Void, Never>?
    private(set) var read: FormReadText?
    /// What the review edits (F3c-tipo): a form of her questions or her health form.
    private(set) var kind = FormImportKind.questions
    /// What the rules saw in the paper (`FormImportKindRules`, D225); the picker starts on it and says so.
    private(set) var suggestedKind: FormImportKind?
    /// Set when the paper is a consent: the screen hands its words to the consent editor (F5c) and closes.
    private(set) var consentRead: FormReadText?
    private(set) var method = FormImportBuilder.Method.rule
    private(set) var isBuilding = false
    /// The questions path: her form's title, its words to the client, and questions, as she edits them.
    var title = ""
    /// What clients read before the questions, at most `CustomFormRules.detailsLimit`: a long introduction read from
    /// paper is cut here, in the field she reviews, not silently on save.
    var details = "" {
        didSet {
            let capped = CustomFormRules.capped(details, to: CustomFormRules.detailsLimit)
            if capped != details { details = capped }
        }
    }
    var questions: [FormImportQuestion] = []
    private(set) var leftOut: [FormImportLeftOut] = []
    /// How many questions the document asks (C7): the review's summary says it, so she can check nothing was lost.
    private(set) var documentQuestionCount = 0
    /// The health path (12.1).
    private(set) var health: FormHealthImport?
    private(set) var catalog: HealthFormCatalog?
    private(set) var isSaving = false
    private(set) var errorMessage: String?
    /// Set once a save worked; the screen closes on it.
    private(set) var saved: FormImportSaved?

    /// What the door and the review say about Apple Intelligence on this iPhone (D189).
    let availability: FormDraftModelAvailability
    let allowsConsent: Bool
    /// She has no Pro: the kinds that need it say so in the picker (D197), not only at Save.
    let lacksPro: Bool

    // MARK: - Dependencies

    let reader: any FormTextReading
    private let builder: FormImportBuilder
    private let forms: FormsService?
    private let templates: (any FormTemplateRepository)?
    private let catalogProvider: any HealthFormCatalogProviding
    private let professions: [ProfessionID]
    private let locale: Locale
    private let now: @Sendable () -> Date

    init(
        reader: any FormTextReading,
        model: any FormDraftModel,
        forms: FormsService?,
        templates: (any FormTemplateRepository)?,
        professions: [ProfessionID],
        catalogProvider: any HealthFormCatalogProviding = BundleHealthFormCatalogProvider(),
        locale: Locale = .current,
        allowsConsent: Bool = false,
        lacksPro: Bool = false,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.reader = reader
        builder = FormImportBuilder(model: model)
        availability = model.availability(for: locale)
        self.forms = forms
        self.templates = templates
        self.professions = professions
        self.catalogProvider = catalogProvider
        self.locale = locale
        self.allowsConsent = allowsConsent
        self.lacksPro = lacksPro
        self.now = now
    }

    /// The Tipo picker's choices, in the canvas's order; the consent only when the consent editor takes it.
    var kinds: [FormImportKind] {
        [.questions, .health, .consent].filter { $0 != .consent || allowsConsent }
    }

    /// The choice shows the Pro label: it needs Pro and she has none (D197).
    func showsPro(_ kind: FormImportKind) -> Bool {
        lacksPro && kind.needsPro
    }

    // MARK: - Reading

    /// What she picked behind the door: read it, or say why it could not be opened.
    func start(_ pick: Result<FormImportSource, FormTextReadError>) {
        switch pick {
        case .success(let source): read(source)
        case .failure(let error): failReading(error)
        }
    }

    /// Fire-and-forget entry point; `readAsync` is what tests await.
    func read(_ source: FormImportSource) {
        guard !isReading, !isBuilding else { return }
        readTask = Task { await readAsync(source) }
    }

    /// Reads the text, builds the questions and opens the review (F3b → F3c). A second call while one runs does
    /// nothing. Stopped while reading (`cancelReading()`) it says nothing and keeps nothing: she chose to stop.
    func readAsync(_ source: FormImportSource) async {
        guard !isReading, !isBuilding else { return }
        isReading = true
        readError = nil
        progress = nil
        let text: FormReadText
        do {
            text = try await reader.read(source) { [weak self] step in self?.advance(step) }
        } catch {
            isReading = false
            progress = nil
            readError = error == .cancelled ? nil : error
            return
        }
        // The bar stays where reading left it until building says more: no frame at zero between the two.
        isReading = false
        read = text
        await build(text)
        readTask = nil
    }

    private func advance(_ step: FormImportProgress) {
        progress = step.held(after: progress)
    }

    /// The bar's Stop: while reading, the reader stops between pages and nothing is kept; while Apple Intelligence
    /// checks, what was checked so far is kept and the rest stays marked for her to look at (C10).
    func cancelReading() {
        readTask?.cancel()
    }

    func failReading(_ error: FormTextReadError) {
        readError = error
    }

    // MARK: - Building

    /// Builds the draft once, splits it for the health form too, and opens the review on the suggested kind; a consent
    /// goes to its own editor, untouched.
    private func build(_ text: FormReadText) async {
        isBuilding = true
        errorMessage = nil
        defer {
            isBuilding = false
            progress = nil
        }
        let (draft, method) = await builder.draft(from: text, locale: locale) { [weak self] step in
            self?.advance(step)
        }
        self.method = method
        leftOut = draft.leftOut
        documentQuestionCount = draft.documentQuestions.count
        title = draft.title ?? Self.title(fromFile: text.fileName) ?? ""
        details = draft.details
        questions = draft.questions
        if let loaded = try? catalogProvider.catalog(for: AppLocalization(locale: locale)) {
            catalog = loaded
            health = FormImportHealthRules.split(draft, catalog: loaded)
        }
        let suggested = FormImportKindRules.suggested(draft: draft, health: health, allowsConsent: allowsConsent)
        suggestedKind = suggested
        choose(suggested)
        if consentRead == nil { path = [.review] }
    }

    /// The Tipo picker (F3c-tipo): the review switches between her questions and her health form; a consent hands
    /// the words to the consent editor (F5c).
    func choose(_ kind: FormImportKind) {
        errorMessage = nil
        switch kind {
        case .consent:
            guard allowsConsent, let read else { return }
            consentRead = read
        case .health:
            guard health != nil else {
                errorMessage = String(interface: LocalizedStringResource("formImport.error.health"))
                return
            }
            self.kind = .health
        case .questions:
            self.kind = .questions
        }
    }

    private static func title(fromFile name: String?) -> String? {
        guard let name else { return nil }
        let base = (name as NSString).deletingPathExtension.trimmingCharacters(in: .whitespaces)
        return base.isEmpty ? nil : base
    }

    // MARK: - Editing

    /// A question she edited, or one she added with "Add": replaced where it is, or added at the end of the review.
    func update(_ question: CustomFormQuestion) {
        if let index = questions.firstIndex(where: { $0.id == question.id }) {
            questions[index].question = question
        } else if let index = health?.own.firstIndex(where: { $0.id == question.id }) {
            health?.own[index].question = question
        } else if kind == .health {
            health?.own.append(FormImportUnusedRules.added(question))
        } else {
            questions.append(FormImportUnusedRules.added(question))
        }
    }

    func delete(_ id: UUID) {
        questions.removeAll { $0.id == id }
        health?.own.removeAll { $0.id == id }
    }

    /// A drag in the review: the questions at `source` land before `destination`, as a list's move reports it.
    func move(from source: IndexSet, to destination: Int) {
        let moving = source.sorted().map { questions[$0] }
        var rest = questions.enumerated().filter { !source.contains($0.offset) }.map(\.element)
        let target = destination - source.filter { $0 < destination }.count
        rest.insert(contentsOf: moving, at: min(max(target, 0), rest.count))
        questions = rest
    }

    /// The lines of the paper that are not items yet ("Not used", F3c), for the kind on screen.
    var unused: [FormImportLeftOut] {
        kind == .health ? health?.leftOut ?? [] : leftOut
    }

    /// A "Not used" line she tapped: it becomes a question where it stood on the paper, returned so its editor opens.
    @discardableResult
    func use(_ line: FormImportLeftOut) -> CustomFormQuestion {
        let item = FormImportUnusedRules.item(from: line)
        if kind == .health, health != nil {
            health?.leftOut.removeAll { $0.id == line.id }
            health?.own = FormImportUnusedRules.inserting(item, into: health?.own ?? [])
        } else {
            leftOut.removeAll { $0.id == line.id }
            questions = FormImportUnusedRules.inserting(item, into: questions)
        }
        return item.question
    }

    /// "Add" (F3c-mais): whether the item still fits the form, and the blank one its editor opens on.
    func canAdd(_ item: FormItemKind) -> Bool {
        FormItemRules.canAdd(item, to: questions.map(\.question))
    }

    func newItem(_ item: FormItemKind) -> CustomFormQuestion? {
        FormItemRules.newItem(item, in: questions.map(\.question))
    }

    /// A health form question she does not want switched on after all.
    func unmatch(_ key: String) {
        health?.matches.removeAll { $0.key == key }
    }

    func catalogName(for key: String) -> String {
        catalog?.question(for: key)?.name ?? key
    }

    var canSaveQuestions: Bool {
        !isSaving && !title.trimmingCharacters(in: .whitespaces).isEmpty
            && questions.contains { !$0.question.text.trimmingCharacters(in: .whitespaces).isEmpty }
    }

    var canSaveHealth: Bool {
        guard let health else { return false }
        return !isSaving && (!health.matches.isEmpty || !health.own.isEmpty)
    }

    // MARK: - Saving

    func saveQuestions() {
        Task { await saveQuestionsAsync() }
    }

    /// Saves her questions as a new form of hers (Pro, D121), like one built in the builder.
    func saveQuestionsAsync() async {
        guard canSaveQuestions, let forms else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        let form = CustomForm(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            details: details.trimmingCharacters(in: .whitespacesAndNewlines),
            questions: questions.map(\.question), createdAt: now()
        )
        do {
            let outcome = try await forms.save(form)
            saved = .form(outcome.form)
        } catch FormsServiceError.needsPro {
            errorMessage = String(interface: LocalizedStringResource("formImport.error.needsPro"))
        } catch {
            errorMessage = String(interface: LocalizedStringResource("formImport.error.save"))
        }
    }

    func saveHealth() {
        Task { await saveHealthAsync() }
    }

    /// Switches on the matched questions and adds hers to the health form, as its next version (free).
    func saveHealthAsync() async {
        guard canSaveHealth, let health, let catalog, let templates else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            let current = try await templates.currentHealthFormTemplate(
                catalog: catalog, professions: professions, now: now()
            )
            let next = FormImportHealthRules.template(after: health, current: current, catalog: catalog, now: now())
            if next != current { try await templates.save(next) }
            saved = .health(version: next.version)
        } catch {
            errorMessage = String(interface: LocalizedStringResource("formImport.error.save"))
        }
    }
}
