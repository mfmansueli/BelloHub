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
    }

    /// Every stored version of every form.
    private(set) var versions: [CustomForm] = []
    /// The current version of each form, in the order the forms were first made (the library's order).
    private(set) var forms: [CustomForm] = []
    /// Answers received per form (`FormResponseCounting`, FORMS-B). Missing means none.
    private(set) var responseCounts: [UUID: Int] = [:]
    /// Whether `load` has read the vault at least once, so a screen can tell "not read yet" from "no forms".
    private(set) var hasLoaded = false
    private(set) var isLoading = false

    /// Looked up on each use, because the vault may be unavailable (nil) when the store could not be opened.
    private let source: @MainActor () -> (any CustomFormRepository)?
    private let responses: (any FormResponseCounting)?
    private let templateProvider: any FormTemplateLibraryProviding
    private let access: @MainActor () -> FormsAccess
    private let now: @Sendable () -> Date
    private var libraries: [AppLocalization: FormTemplateLibrary] = [:]

    init(
        vault: VaultService,
        subscription: SubscriptionService,
        templates: any FormTemplateLibraryProviding = BundleFormTemplateLibraryProvider(),
        responses: (any FormResponseCounting)? = nil,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        source = { vault.repository }
        access = { [weak subscription] in FormsAccess(hasPro: subscription?.hasActivePlan ?? false) }
        templateProvider = templates
        self.responses = responses
        self.now = now
    }

    init(
        repository: any CustomFormRepository,
        templates: any FormTemplateLibraryProviding = BundleFormTemplateLibraryProvider(),
        responses: (any FormResponseCounting)? = nil,
        access: @escaping @MainActor () -> FormsAccess = { FormsAccess(hasPro: true) },
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        source = { repository }
        self.access = access
        templateProvider = templates
        self.responses = responses
        self.now = now
    }

    /// What she may do on her plan right now (D121).
    var currentAccess: FormsAccess { access() }

    // MARK: - Reading

    /// Reads every version and the answer counts. A failure throws and keeps what was shown: a locked vault must not
    /// blank a library that is already on screen. A count that cannot be read shows none rather than failing.
    func load() async throws {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        let repository = try requireRepository()
        apply(try await repository.customForms())
        responseCounts = (try? await responses?.responseCounts()) ?? responseCounts
        hasLoaded = true
    }

    /// The current version of a form.
    func form(_ formID: UUID) -> CustomForm? {
        forms.first { $0.formID == formID }
    }

    /// Every stored version of a form, oldest first.
    func versions(of formID: UUID) -> [CustomForm] {
        versions.filter { $0.formID == formID }.sorted { $0.version < $1.version }
    }

    /// The version an answer was given on, to read and score it against its own questions.
    func version(_ version: Int, of formID: UUID) -> CustomForm? {
        CustomFormRules.version(version, of: formID, in: versions)
    }

    func responseCount(for formID: UUID) -> Int {
        responseCounts[formID] ?? 0
    }

    // MARK: - Templates

    /// The templates offered to her professions, in her language (English words when hers are missing). Empty
    /// when the bundle cannot be read: the library then shows only Blank.
    func templates(for professions: [ProfessionID], localization: AppLocalization) -> [FormTemplate] {
        library(for: localization)?.templates(for: professions) ?? []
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
    /// version meanwhile (the vault refuses), it saves the next version instead.
    @discardableResult
    func save(_ draft: CustomForm) async throws -> SaveOutcome {
        let current = versions(of: draft.formID).last
        let rights = access()
        guard current == nil ? rights.canCreate : rights.canEdit else { throw FormsServiceError.needsPro }
        let cleaned = CustomFormRules.cleaned(draft)
        let issues = CustomFormRules.saveIssues(cleaned)
        guard issues.isEmpty else { throw FormsServiceError.invalid(issues) }
        let repository = try requireRepository()
        guard let current else {
            var created = cleaned
            created.usedAt = nil
            try await repository.save(created)
            apply(try await repository.customForms())
            return .created(form(created.formID) ?? created)
        }
        let edited = CustomFormRules.edited(current, to: cleaned, now: now())
        if edited == current { return .unchanged(current) }
        do {
            try await repository.save(edited)
        } catch FormTemplateError.versionLocked {
            apply(try await repository.customForms())
            guard let locked = versions(of: draft.formID).last else { throw FormTemplateError.versionLocked }
            let next = CustomFormRules.edited(locked, to: cleaned, now: now())
            try await repository.save(next)
            apply(try await repository.customForms())
            return .newVersion(next)
        }
        apply(try await repository.customForms())
        return edited.version == current.version ? .updated(edited) : .newVersion(edited)
    }

    /// Marks a version as sent, before its first link is made (FORMS-B): from then on it is locked and a change saves
    /// the next version. Not a Pro check: the send itself is gated by `FormsAccess.canSend`.
    @discardableResult
    func markUsed(formID: UUID, version: Int) async throws -> CustomForm {
        let repository = try requireRepository()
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

    private func requireRepository() throws -> any CustomFormRepository {
        guard let repository = source() else { throw FormsServiceError.unavailable }
        return repository
    }
}
