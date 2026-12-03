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
    private(set) var errorMessage: String?
    /// The version of the health form she asks today; nil until it is read.
    private(set) var healthVersion: Int?
    /// The form she asked to archive, the draft she asked to discard, and the form (never sent) she asked to delete.
    var archiving: CustomForm?
    var discarding: RemovalRequest<CustomFormDraft>?
    var deleting: RemovalRequest<CustomForm>?
    /// What she is looking for among her forms.
    var query = ""
    let host: FormsHost

    private let forms: FormsService
    private let links: FormLinkService?
    private let toasts: ToastService?
    private let professions: @MainActor () -> [ProfessionID]
    private let localization: AppLocalization
    private let health: (any HealthRepository)?
    private let responses: FormResponseService?
    private let deletion: FormDeletion
    private let catalogProvider: any HealthFormCatalogProviding
    private let now: @Sendable () -> Date

    init(
        forms: FormsService,
        professions: @escaping @MainActor () -> [ProfessionID],
        localization: AppLocalization,
        health: (any HealthRepository)? = nil,
        responses: FormResponseService? = nil,
        links: FormLinkService? = nil,
        toasts: ToastService? = nil,
        catalogProvider: any HealthFormCatalogProviding = BundleHealthFormCatalogProvider(),
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.forms = forms
        self.professions = professions
        self.localization = localization
        self.health = health
        self.responses = responses
        self.links = links
        self.toasts = toasts
        deletion = FormDeletion(forms: forms, links: links, responses: responses, toasts: toasts)
        host = FormsHost(forms: forms)
        self.catalogProvider = catalogProvider
        self.now = now
    }

    // MARK: - State

    var yours: [CustomForm] { forms.active }
    /// Forms she is building and has never saved.
    var drafts: [CustomFormDraft] { forms.newFormDrafts }
    /// Only a long list has a search (D151).
    var showsSearch: Bool { ChoiceSearch.showsSearch(optionCount: yours.count + drafts.count) }
    var shownForms: [CustomForm] { isSearching ? yours.filter { matches($0.title) } : yours }
    var shownDrafts: [CustomFormDraft] { isSearching ? drafts.filter { matches($0.form.title) } : drafts }
    var hasNoMatch: Bool { isSearching && shownForms.isEmpty && shownDrafts.isEmpty }
    var archivedCount: Int { forms.archived.count }
    /// She has no form: known only once they were read.
    var isEmpty: Bool { hasLoaded && yours.isEmpty && drafts.isEmpty }
    /// She has forms and her plan ended: everything reads, nothing is made.
    var planEnded: Bool { access.hasEnded(ownsForms: !forms.forms.isEmpty) }
    /// The answers could not be counted: said once, over the list, never as zero.
    var countsFailed: Bool { responses?.countsFailed ?? false }
    var templates: [FormTemplate] { forms.templates(for: professions(), localization: localization) }
    var access: FormsAccess { forms.currentAccess }
    var hasLoaded: Bool { forms.hasLoaded }
    /// Not read yet, with nothing on screen; a refresh keeps the list, and a failure says so instead.
    var isLoading: Bool { !hasLoaded && errorMessage == nil }

    /// Answers received, nil when they could not be counted.
    func responses(for form: CustomForm) -> Int? {
        responses?.count(for: form.formID)
    }

    /// Answers she has not reviewed; none while they could not be counted (the notice says so).
    func newResponses(for form: CustomForm) -> Int {
        countsFailed ? 0 : responses?.newCount(for: form.formID) ?? 0
    }

    /// Links the clients can still answer.
    func openLinks(of form: CustomForm) -> Int {
        guard let links else { return 0 }
        return links.links(ofForm: form.formID).count { links.state(of: $0).isOpen }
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
        await links?.load()
        await loadHealthVersion()
    }

    /// "Try again" on the counts.
    func recount() {
        Task { await responses?.load() }
    }

    // MARK: - Actions

    /// One of her forms: its page.
    func open(_ form: CustomForm) {
        host.route = .page(formID: form.formID)
    }

    func actions(for form: CustomForm) -> FormActions {
        FormActions(
            test: { [host] in host.test(form) }, edit: { [host] in host.edit(form) },
            duplicate: { [host] in host.duplicate(form) }, archive: { [weak self] in self?.archiving = form },
            delete: deletion.canDelete(form) ? { [weak self] in self?.deleting = .delete(form) } : nil
        )
    }

    func delete(_ form: CustomForm) {
        Task { await deleteNow(form) }
    }

    func deleteNow(_ form: CustomForm) async {
        errorMessage = await deletion.delete(form)
    }

    func archive(_ form: CustomForm) {
        Task { await archiveNow(form) }
    }

    func archiveNow(_ form: CustomForm) async {
        do {
            try await forms.setArchived(true, formID: form.formID)
            toasts?.show(String(interface: LocalizedStringResource("forms.archive.done")))
        } catch {
            errorMessage = String(interface: LocalizedStringResource("forms.error.save"))
        }
    }

    func discard(_ draft: CustomFormDraft) {
        Task { await discardNow(draft) }
    }

    func discardNow(_ draft: CustomFormDraft) async {
        do {
            try await forms.forgetDraft(of: draft.id)
            toasts?.show(String(interface: LocalizedStringResource("forms.draft.discarded")))
        } catch {
            errorMessage = String(interface: LocalizedStringResource("forms.error.save"))
        }
    }

    // MARK: - Private

    private var isSearching: Bool {
        showsSearch && !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func matches(_ title: String) -> Bool {
        ChoiceSearch.matches([title], query: query.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    /// The health form's version for its row. A failure leaves the row without it: the health screen says why.
    private func loadHealthVersion() async {
        guard let health, let catalog = try? catalogProvider.catalog(for: localization) else { return }
        let current = try? await health.currentHealthFormTemplate(
            catalog: catalog, professions: professions(), now: now()
        )
        healthVersion = current?.version ?? healthVersion
    }
}
