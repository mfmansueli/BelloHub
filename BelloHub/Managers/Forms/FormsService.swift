//
//  FormsService.swift
//  BelloHub
//

import Foundation
import Observation

/// Her own forms (Pro, D121), as the signed-in professional sees them: the current version of each form for the
/// library, every stored version for reading old answers, how many answers each has, and the profession templates.
/// Screens read it and write through it; nothing else touches the vault for her forms. Created once in
/// `AppDependencies` and read with `@Environment(FormsService.self)`.
///
/// The published values change **only after the vault confirms a write** (CLAUDE.md section 2). Saving goes through
/// `CustomFormRules.edited`, so a change to a used version becomes the next version and old answers keep theirs.
@MainActor
@Observable
final class FormsService {
    /// What a save did, for the builder's toast.
    enum SaveOutcome: Equatable {
        case created(CustomForm)
        case updated(CustomForm)
        /// Saved as the next version: the one before had been sent.
        case newVersion(CustomForm)
        case unchanged(CustomForm)

        var form: CustomForm {
            switch self {
            case .created(let form), .updated(let form), .newVersion(let form), .unchanged(let form): form
            }
        }

        /// What two saves in a row did, told as one: still created, or still a new version, with the later form.
        func followed(by later: SaveOutcome) -> SaveOutcome {
            switch (self, later) {
            case (.created, _): .created(later.form)
            case (.newVersion, _): .newVersion(later.form)
            case (.updated, .unchanged): self
            case (.updated, _), (.unchanged, _): later
            }
        }
    }

    /// Every stored version of every form.
    private(set) var versions: [CustomForm] = []
    /// The current version of each form, in the order the forms were first made (the library's order).
    private(set) var forms: [CustomForm] = []
    /// What she is building and has not saved (`CustomFormDraft`), one per form.
    private(set) var drafts: [CustomFormDraft] = []
    /// Whether `load` has read the vault at least once, so a screen can tell "not read yet" from "no forms".
    private(set) var hasLoaded = false
    private(set) var isLoading = false
    /// Changes with every sign-out, so nothing that was being read or written before it comes back into memory.
    @ObservationIgnored private var generation = 0
    @ObservationIgnored private var loadTask: Task<Void, any Error>?

    /// Looked up on each use, because the vault may be unavailable (nil) when the store could not be opened.
    private let source: @MainActor () -> (any CustomFormRepository)?
    private let templateProvider: any FormTemplateLibraryProviding
    private let access: @MainActor () -> FormsAccess
    private let now: @Sendable () -> Date
    private var libraries: [AppLocalization: FormTemplateLibrary] = [:]

    init(
        vault: VaultService,
        subscription: SubscriptionService,
        templates: any FormTemplateLibraryProviding = BundleFormTemplateLibraryProvider(),
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        source = { vault.repository }
        access = { [weak subscription] in
            FormsAccess(hasPro: subscription?.hasActivePlan ?? false, isKnown: subscription?.knowsPlan ?? false)
        }
        templateProvider = templates
        self.now = now
    }

    init(
        repository: any CustomFormRepository,
        templates: any FormTemplateLibraryProviding = BundleFormTemplateLibraryProvider(),
        access: @escaping @MainActor () -> FormsAccess = { FormsAccess(hasPro: true) },
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        source = { repository }
        self.access = access
        templateProvider = templates
        self.now = now
    }

    /// What she may do on her plan right now (D121).
    var currentAccess: FormsAccess { access() }

    // MARK: - Reading

    /// Reads every version. A failure throws and keeps what was shown: a locked vault must not blank a library that is
    /// already on screen. How many answers each form received is `FormResponseService`'s.
    /// Two callers share one reading, so the second has the forms too when it goes on.
    func load() async throws {
        if let loadTask { return try await loadTask.value }
        let started = generation
        let task = Task { try await read(started) }
        loadTask = task
        isLoading = true
        defer {
            if loadTask == task { loadTask = nil }
            isLoading = loadTask != nil
        }
        try await task.value
    }

    private func read(_ started: Int) async throws {
        let repository = try requireRepository()
        let stored = try await repository.customForms()
        // The forms show even when the drafts cannot be read.
        let kept = try? await repository.customFormDrafts()
        guard started == generation else { return }
        apply(stored)
        drafts = kept ?? drafts
        hasLoaded = true
    }

    /// The current version of a form.
    func form(_ formID: UUID) -> CustomForm? {
        forms.first { $0.formID == formID }
    }

    /// Her forms in the list: those she has not archived.
    var active: [CustomForm] { forms.filter { !$0.isArchived } }
    /// The forms she archived.
    var archived: [CustomForm] { forms.filter(\.isArchived) }
    /// The drafts of forms never saved, the latest first.
    var newFormDrafts: [CustomFormDraft] { CustomFormDraftRules.newForms(drafts, saved: forms) }

    /// What she left half-done on a form, or on one never saved.
    func draft(for formID: UUID) -> CustomFormDraft? {
        drafts.first { $0.id == formID }
    }

    /// Every stored version of a form, oldest first.
    func versions(of formID: UUID) -> [CustomForm] {
        versions.filter { $0.formID == formID }.sorted { $0.version < $1.version }
    }

    /// The version an answer was given on, to read and score it against its own questions.
    func version(_ version: Int, of formID: UUID) -> CustomForm? {
        CustomFormRules.version(version, of: formID, in: versions)
    }

    // MARK: - Templates

    /// The templates offered to her professions, in her language (English words when hers are missing). Empty
    /// when the bundle cannot be read: the library then shows only Blank.
    func templates(for professions: [ProfessionID], localization: AppLocalization) -> [FormTemplate] {
        library(for: localization)?.templates(for: professions) ?? []
    }

    /// Every template of the library in one language, for the gallery's profession filter (A20a).
    func allTemplates(localization: AppLocalization) -> [FormTemplate] {
        library(for: localization)?.templates ?? []
    }

    func template(_ key: String, localization: AppLocalization) -> FormTemplate? {
        library(for: localization)?.template(key)
    }

    /// A draft of her own copy of a template (not stored until she saves it in the builder).
    func draft(from template: FormTemplate) -> CustomForm {
        CustomFormRules.copy(of: template.form, templateKey: template.key, now: now())
    }

    /// A blank draft (not stored until she saves it).
    func blankDraft() -> CustomForm {
        CustomFormRules.blank(now: now())
    }

    // MARK: - Writing

    /// Saves the builder's draft: a new form, an edit in place, or the next version when the current one was sent.
    /// Needs Pro (D121) and a form with no issues (`CustomFormRules.saveIssues`). If another iPhone sent the
    /// version meanwhile (the vault refuses), or saved one after `baseVersion` (the version the draft was begun on),
    /// it saves the next version instead: nothing she has not seen is replaced.
    @discardableResult
    func save(_ draft: CustomForm, basedOn baseVersion: Int? = nil) async throws -> SaveOutcome {
        let repository = try await freshRepository()
        let current = versions(of: draft.formID).last
        let rights = access()
        guard current == nil ? rights.canCreate : rights.canEdit else { throw FormsServiceError.needsPro }
        let cleaned = CustomFormRules.cleaned(draft)
        let issues = CustomFormRules.saveIssues(cleaned)
        guard issues.isEmpty else { throw FormsServiceError.invalid(issues) }
        guard let current else {
            var created = cleaned
            created.usedAt = nil
            try await repository.save(created)
            apply(try await repository.customForms())
            return .created(form(created.formID) ?? created)
        }
        let edited = CustomFormRules.edited(current, to: cleaned, basedOn: baseVersion, now: now())
        if edited == current { return .unchanged(current) }
        do {
            try await repository.save(edited)
        } catch FormTemplateError.versionLocked {
            apply(try await repository.customForms())
            guard let locked = versions(of: draft.formID).last else { throw FormTemplateError.versionLocked }
            let next = CustomFormRules.edited(locked, to: cleaned, basedOn: baseVersion, now: now())
            try await repository.save(next)
            apply(try await repository.customForms())
            return .newVersion(next)
        }
        apply(try await repository.customForms())
        return edited.version == current.version ? .updated(edited) : .newVersion(edited)
    }

    /// Her own copy of one of her forms, for the builder (not stored until she saves it).
    func duplicateDraft(of form: CustomForm) -> CustomForm {
        CustomFormRules.duplicate(of: form, existingTitles: forms.map(\.title) + drafts.map(\.form.title), now: now())
    }

    /// Archives a form, or brings it back: it leaves the list and the send sheet, and nothing of it is deleted.
    func setArchived(_ isArchived: Bool, formID: UUID) async throws {
        let repository = try await freshRepository()
        guard let current = form(formID) else { throw FormsServiceError.unavailable }
        guard current.isArchived != isArchived else { return }
        let changed = isArchived
            ? CustomFormRules.archived(current, at: now()) : CustomFormRules.restored(current, at: now())
        try await repository.save(changed)
        apply(try await repository.customForms())
    }

    /// Deletes a form that was never sent, its versions and its draft. The vault counts its links and answers again
    /// in the same write (`CustomFormRules.canDelete`) and refuses with `FormTemplateError.inUse`; what it cannot read
    /// throws too, and nothing is deleted. Not a Pro check: what she made is hers to remove.
    func delete(formID: UUID) async throws {
        let repository = try await freshRepository()
        try await repository.deleteCustomForm(formID: formID)
        apply(try await repository.customForms())
        drafts.removeAll { $0.id == formID }
    }

    // MARK: - Drafts

    /// Keeps what she wrote so far. Not a Pro check: what she already wrote is hers.
    func keep(_ draft: CustomFormDraft) async throws {
        let started = generation
        try await requireRepository().save(draft)
        guard started == generation else { return }
        drafts.removeAll { $0.id == draft.id }
        drafts.append(draft)
    }

    /// She saved the form, discarded the draft, or left it as it was.
    func forgetDraft(of formID: UUID) async throws {
        try await requireRepository().deleteCustomFormDraft(formID: formID)
        drafts.removeAll { $0.id == formID }
    }

    /// Sign-out: nothing she wrote stays in memory for the next account.
    func clear() {
        generation += 1
        loadTask = nil
        versions = []
        forms = []
        drafts = []
        hasLoaded = false
    }

    // MARK: - Versions

    /// Marks a version as sent, once the server has its first link (FORMS-B): from then on it is locked and a change
    /// saves the next version. Not a Pro check: the send itself is gated by `FormsAccess.canSend`.
    @discardableResult
    func markUsed(formID: UUID, version: Int) async throws -> CustomForm {
        let repository = try await freshRepository()
        guard let stored = self.version(version, of: formID) else { throw FormsServiceError.unavailable }
        let used = CustomFormRules.markingUsed(stored, now: now())
        guard used != stored else { return stored }
        try await repository.save(used)
        apply(try await repository.customForms())
        return used
    }

    // MARK: - Private

    private func apply(_ stored: [CustomForm]) {
        versions = stored
        forms = CustomFormRules.currentVersions(of: stored)
    }

    private func library(for localization: AppLocalization) -> FormTemplateLibrary? {
        if let cached = libraries[localization] { return cached }
        guard let loaded = try? templateProvider.library(for: localization) else { return nil }
        libraries[localization] = loaded
        return loaded
    }

    /// The vault, with the forms read again: what is written next starts from what her other iPhone left there.
    private func freshRepository() async throws -> any CustomFormRepository {
        let repository = try requireRepository()
        apply(try await repository.customForms())
        return repository
    }

    /// The vault now, or nil when it could not be opened (the consent pages' extension reads it).
    var vaultRepository: (any CustomFormRepository)? { source() }

    private func requireRepository() throws -> any CustomFormRepository {
        guard let repository = source() else { throw FormsServiceError.unavailable }
        return repository
    }
}
