//
//  FormImportViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// Her own form, imported (plan section F, canvases formularios-refino 8, 12.1): where it comes from, reading it on
/// the iPhone, what it is, and the review before saving, as a form of her questions (Pro) or into her health form
/// (free). Everything runs on the iPhone; the picture or file is read in memory and let go (docs/06).
@MainActor
@Observable
final class FormImportViewModel {
    // MARK: - State

    var path: [FormImportRoute] = []
    private(set) var isReading = false
    /// How far the read is (C10): the bar above the button says "Reading page 4 of 13 · 31%".
    private(set) var readProgress: FormImportProgress?
    private(set) var readError: FormTextReadError?
    private var readTask: Task<Void, Never>?
    private(set) var read: FormReadText?
    var kind: FormImportKind?
    private(set) var method = FormImportBuilder.Method.rule
    private(set) var isBuilding = false
    /// How far the build is (C10): the bar above Continue while Apple Intelligence checks the unclear items.
    private(set) var buildProgress: FormImportProgress?
    private var buildTask: Task<Void, Never>?
    /// The questions path: her form's title, its words to the client, and questions, as she edits them.
    var title = ""
    var details = ""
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
    /// She has no Pro: the choices that need it say so before she picks one (D197), not only at Save.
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

    /// The choices of "What is it?": the consent only when the consent package handles it.
    var kinds: [FormImportKind] {
        FormImportKind.allCases.filter { $0 != .consent || allowsConsent }
    }

    /// The choice shows the Pro badge: it needs Pro and she has none.
    func showsPro(_ kind: FormImportKind) -> Bool {
        lacksPro && kind.needsPro
    }

    // MARK: - Reading

    /// Fire-and-forget entry point for a source row; `readAsync` is what tests await.
    func read(_ source: FormImportSource) {
        guard !isReading else { return }
        readTask = Task { await readAsync(source) }
    }

    /// Reads the text and goes on to "What is it?". A second call while one is reading does nothing. Stopped by
    /// `cancelReading()`, it says nothing: she chose to stop.
    func readAsync(_ source: FormImportSource) async {
        guard !isReading else { return }
        isReading = true
        readError = nil
        readProgress = nil
        defer {
            isReading = false
            readProgress = nil
            readTask = nil
        }
        do {
            read = try await reader.read(source) { [weak self] step in self?.readProgress = step }
            kind = nil
            path = [.kind]
        } catch .cancelled {
            readError = nil
        } catch {
            readError = error
        }
    }

    /// The bar's Stop: the reader stops between pages and nothing is kept.
    func cancelReading() {
        readTask?.cancel()
    }

    func failReading(_ error: FormTextReadError) {
        readError = error
    }

    // MARK: - Building

    func proceed() {
        guard !isBuilding else { return }
        buildTask = Task { await proceedAsync() }
    }

    /// The bar's Stop while building: what was checked so far is kept, the rest stays marked for her to look at.
    func cancelBuilding() {
        buildTask?.cancel()
    }

    /// Builds the questions for the chosen kind and opens its review. The consent goes to its own package, untouched.
    func proceedAsync() async {
        guard let read, let kind, kind != .consent, !isBuilding else { return }
        isBuilding = true
        errorMessage = nil
        buildProgress = nil
        defer {
            isBuilding = false
            buildProgress = nil
            buildTask = nil
        }
        let (draft, method) = await builder.draft(from: read, locale: locale) { [weak self] step in
            self?.buildProgress = step
        }
        self.method = method
        leftOut = draft.leftOut
        documentQuestionCount = draft.documentQuestions.count
        switch kind {
        case .questions:
            title = draft.title ?? Self.title(fromFile: read.fileName) ?? ""
            details = draft.details
            questions = draft.questions
            path.append(.questions)
        case .health:
            do {
                let loaded = try catalogProvider.catalog(for: AppLocalization(locale: locale))
                catalog = loaded
                health = FormImportHealthRules.split(draft, catalog: loaded)
                path.append(.health)
            } catch {
                errorMessage = String(interface: LocalizedStringResource("formImport.error.health"))
            }
        case .consent:
            break
        }
    }

    private static func title(fromFile name: String?) -> String? {
        guard let name else { return nil }
        let base = (name as NSString).deletingPathExtension.trimmingCharacters(in: .whitespaces)
        return base.isEmpty ? nil : base
    }

    // MARK: - Editing

    func update(_ question: CustomFormQuestion) {
        if let index = questions.firstIndex(where: { $0.id == question.id }) {
            questions[index].question = question
        } else if let index = health?.own.firstIndex(where: { $0.id == question.id }) {
            health?.own[index].question = question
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
