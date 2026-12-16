//
//  FormTemplatesViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// Screen 6.14: which questions the health form asks, in what order, and how often she asks again. No consent texts
/// (D55). D364: one list of every question in the client's order, the app's and hers mixed; the app's can be switched
/// off and moved, hers added, edited, moved and deleted, on every plan. Saving goes through
/// `HealthFormTemplateRules.edited`: changing the questions or their order starts a new version and never touches a
/// form that was already signed; changing only "ask again every" updates the current version.
@MainActor
@Observable
final class FormTemplatesViewModel {
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    private(set) var errorMessage: String?
    private(set) var catalog: HealthFormCatalog?
    /// The version she asks today, as stored.
    private(set) var template: HealthFormTemplate?
    /// The app's questions the screen offers: what applies to her professions plus anything already on.
    private(set) var offered: [HealthQuestion] = []
    private(set) var isSaving = false
    /// True from a successful save until she changes something again.
    private(set) var didSave = false
    /// The questions she asks, in the client's order: the app's she switched on and hers. A key this version does not
    /// know stays in it, unseen, so saving keeps it.
    private(set) var askedKeys: [String] = [] {
        didSet { if askedKeys != oldValue { didSave = false } }
    }
    var reviewMonths = HealthFormTemplateRules.defaultReviewMonths {
        didSet { if reviewMonths != oldValue { didSave = false } }
    }
    /// The questions she wrote (12.2), in the order she wrote them; `askedKeys` places them. Saving a change makes a
    /// new version.
    private(set) var ownQuestions: [HealthOwnQuestion] = [] {
        didSet { if ownQuestions != oldValue { didSave = false } }
    }
    private let repository: (any HealthRepository)?
    private let profile: ProfileService
    private let catalogProvider: any HealthFormCatalogProviding
    private let localization: AppLocalization
    private let toasts: ToastService?
    private let now: @Sendable () -> Date

    init(
        repository: (any HealthRepository)?,
        profile: ProfileService,
        catalogProvider: any HealthFormCatalogProviding = BundleHealthFormCatalogProvider(),
        locale: Locale = .current,
        toasts: ToastService? = nil,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.repository = repository
        self.profile = profile
        self.catalogProvider = catalogProvider
        self.localization = AppLocalization(locale: locale)
        self.toasts = toasts
        self.now = now
    }

    // MARK: - Loading

    /// Fire-and-forget entry point for a retry button; `load()` is what the screen awaits.
    func reload() {
        Task { await load() }
    }

    /// Reads the catalog and the version she asks today (storing the default as version 1 the first time, so a form
    /// signed on it can always find its questions). A second call while one is running does nothing.
    func load() async {
        guard !isLoading else { return }
        guard let repository else {
            errorMessage = String(interface: LocalizedStringResource("formTemplates.error.load"))
            return
        }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        let professions = profile.profile?.professions ?? []
        do {
            let loadedCatalog = try catalogProvider.catalog(for: localization)
            let current = try await repository.currentHealthFormTemplate(
                catalog: loadedCatalog, professions: professions, now: now()
            )
            catalog = loadedCatalog
            template = current
            offered = HealthFormTemplateRules.offeredQuestions(in: loadedCatalog, for: professions, template: current)
            ownQuestions = current.ownQuestions
            askedKeys = current.allQuestionKeys
            reviewMonths = current.reviewEveryMonths
            didSave = false
            hasLoaded = true
        } catch {
            errorMessage = String(interface: LocalizedStringResource("formTemplates.error.load"))
        }
    }

    // MARK: - Rows

    /// Every question the client is asked, in her order: the app's she switched on and hers.
    var askedRows: [HealthFormQuestionRow] {
        askedKeys.compactMap { key in
            if let own = ownQuestions.first(where: { $0.key == key }) { return .own(own) }
            return offered.first { $0.key == key }.map(HealthFormQuestionRow.app)
        }
    }

    /// The app's questions she switched off, in the catalog's order.
    var switchedOff: [HealthQuestion] {
        offered.filter { !askedKeys.contains($0.key) }
    }

    // MARK: - Editing

    func isOn(_ question: HealthQuestion) -> Bool {
        askedKeys.contains(question.key)
    }

    /// Switching one of the app's questions back on puts it where it was, or last when it was off as she opened the
    /// screen (`HealthFormTemplateRules.askingAgain`).
    func setOn(_ isOn: Bool, for question: HealthQuestion) {
        if isOn {
            askedKeys = HealthFormTemplateRules.askingAgain(
                question.key, in: askedKeys, opened: template?.allQuestionKeys ?? []
            )
        } else {
            askedKeys.removeAll { $0 == question.key }
        }
    }

    /// The list's `onMove`, by the rows' offsets (`askedRows`). A key the rows do not show keeps its place after them.
    func move(from source: IndexSet, to destination: Int) {
        let shown = askedRows.map(\.key).movingElements(at: source, to: destination)
        askedKeys = shown + askedKeys.filter { !shown.contains($0) }
    }

    /// Adds her question last, or puts the edited one in its place.
    func saveOwn(_ question: HealthOwnQuestion) {
        if let index = ownQuestions.firstIndex(where: { $0.key == question.key }) {
            ownQuestions[index] = question
        } else {
            ownQuestions.append(question)
            askedKeys.append(question.key)
        }
    }

    /// Takes her question out once she said yes to Delete's question (D363); until Save, Cancel still brings it back.
    /// Once saved, the answers already given keep it, in the version they answered (D131).
    func deleteOwn(_ key: String) {
        ownQuestions.removeAll { $0.key == key }
        askedKeys.removeAll { $0 == key }
    }

    /// What saving would store, or nil before the screen has loaded.
    private var edited: HealthFormTemplate? {
        guard let catalog, let template else { return nil }
        return HealthFormTemplateRules.edited(
            template, asking: askedKeys, reviewEveryMonths: reviewMonths, ownQuestions: ownQuestions,
            in: catalog, now: now()
        )
    }

    var hasChanges: Bool {
        guard let template, let edited else { return false }
        return edited != template
    }

    /// At least one question must stay on: a form that asks nothing is not a health form.
    var hasNoQuestionsOn: Bool { hasLoaded && askedRows.isEmpty }

    var canSave: Bool { !isSaving && hasChanges && !hasNoQuestionsOn }

    /// The version she asks today. Saving a change to the questions makes it the next one.
    var currentVersion: Int? { template?.version }

    // MARK: - Saving

    /// Fire-and-forget entry point for the button; `saveAsync()` is what tests await.
    func save() {
        Task { await saveAsync() }
    }

    func saveAsync() async {
        guard canSave, let repository, let edited else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            try await repository.save(edited)
            template = edited
            ownQuestions = edited.ownQuestions
            askedKeys = edited.allQuestionKeys
            reviewMonths = edited.reviewEveryMonths
            didSave = true
            // Save dims in the corner; VoiceOver hears it too (C41).
            toasts?.announce(HealthToast.questionsSaved.text, haptic: true)
        } catch {
            errorMessage = String(interface: LocalizedStringResource("health.error.save"))
        }
    }
}
