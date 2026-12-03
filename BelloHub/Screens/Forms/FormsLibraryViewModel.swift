//
//  FormsLibraryViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// Mais › Forms (FORMS-A, D121, D122): her forms, the templates of her professions and the health form. Creating,
/// using a template or editing needs Pro; without it the same buttons open the Pro sheet, never a dead button, and
/// everything she already has stays open.
@MainActor
@Observable
final class FormsLibraryViewModel {
    /// A form open in the builder: one of hers, or a draft from Blank or a template (not stored until she saves).
    struct BuilderRoute: Identifiable, Hashable {
        let draft: CustomForm
        var id: UUID { draft.formID }
    }

    private(set) var errorMessage: String?
    /// The version of the health form she asks today; nil until it is read.
    private(set) var healthVersion: Int?
    var builder: BuilderRoute?
    var showsNewForm = false
    var showsPro = false
    var showsHealth = false
    /// What she picked in the New form sheet: the builder opens once the sheet has gone, so the push is not lost.
    private var picked: BuilderRoute?

    private let forms: FormsService
    private let professions: @MainActor () -> [ProfessionID]
    private let localization: AppLocalization
    private let health: (any HealthRepository)?
    private let responses: FormResponseService?
    private let catalogProvider: any HealthFormCatalogProviding
    private let now: @Sendable () -> Date

    init(
        forms: FormsService,
        professions: @escaping @MainActor () -> [ProfessionID],
        localization: AppLocalization,
        health: (any HealthRepository)? = nil,
        responses: FormResponseService? = nil,
        catalogProvider: any HealthFormCatalogProviding = BundleHealthFormCatalogProvider(),
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.forms = forms
        self.professions = professions
        self.localization = localization
        self.health = health
        self.responses = responses
        self.catalogProvider = catalogProvider
        self.now = now
    }

    // MARK: - State

    var yours: [CustomForm] { forms.forms }
    var templates: [FormTemplate] { forms.templates(for: professions(), localization: localization) }
    var access: FormsAccess { forms.currentAccess }
    var hasLoaded: Bool { forms.hasLoaded }
    /// The first read, with nothing on screen yet; a refresh keeps the list.
    var isLoading: Bool { forms.isLoading && !forms.hasLoaded }

    /// Answers received, nil when they could not be counted.
    func responses(for form: CustomForm) -> Int? {
        responses?.count(for: form.formID)
    }

    // MARK: - Loading

    func reload() {
        Task { await load() }
    }

    func load() async {
        errorMessage = nil
        do {
            try await forms.load()
        } catch {
            errorMessage = String(interface: LocalizedStringResource("forms.error.load"))
        }
        await responses?.load()
        await loadHealthVersion()
    }

    // MARK: - Actions

    /// "Create form": the New form sheet with Pro, the Pro sheet without.
    func create() {
        if access.canCreate { showsNewForm = true } else { showsPro = true }
    }

    /// "Use" on a template: her own copy in the builder (D122), or the Pro sheet.
    func use(_ template: FormTemplate) {
        guard access.canCreate else {
            showsPro = true
            return
        }
        builder = BuilderRoute(draft: forms.draft(from: template))
    }

    /// One of her forms: the builder, read-only when Pro ended (D121).
    func open(_ form: CustomForm) {
        builder = BuilderRoute(draft: form)
    }

    /// Blank (nil) or a template, picked in the New form sheet.
    func pick(_ template: FormTemplate?) {
        picked = BuilderRoute(draft: template.map(forms.draft(from:)) ?? forms.blankDraft())
        showsNewForm = false
    }

    func newFormSheetDismissed() {
        guard let picked else { return }
        builder = picked
        self.picked = nil
    }

    // MARK: - Private

    /// The health form's version for its row. A failure leaves the row without it: the health screen says why.
    private func loadHealthVersion() async {
        guard let health, let catalog = try? catalogProvider.catalog(for: localization) else { return }
        let current = try? await health.currentHealthFormTemplate(
            catalog: catalog, professions: professions(), now: now()
        )
        healthVersion = current?.version ?? healthVersion
    }
}
