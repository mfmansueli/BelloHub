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
    /// The newest answers that wait for her, with who answered and the points ("To see").
    private(set) var waiting: [FormAnswerRow] = []
    /// The draft she asked to discard, and the form (never sent) she asked to delete.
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
    private let clients: (any ClientRepository)?
    private let deletion: FormDeletion
    private let archiving: FormArchiving
    private let catalogProvider: any HealthFormCatalogProviding
    private let now: @Sendable () -> Date

    init(
        forms: FormsService,
        professions: @escaping @MainActor () -> [ProfessionID],
        localization: AppLocalization,
        health: (any HealthRepository)? = nil,
        responses: FormResponseService? = nil,
        clients: (any ClientRepository)? = nil,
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
        self.clients = clients
        archiving = FormArchiving(forms: forms, links: links, toasts: toasts)
        deletion = FormDeletion(forms: forms, links: links, responses: responses, toasts: toasts)
        host = FormsHost(forms: forms)
        self.catalogProvider = catalogProvider
        self.now = now
    }

    // MARK: - State

    var yours: [CustomForm] { forms.active }
    /// Forms she is building and has never saved.
    var drafts: [CustomFormDraft] { forms.newFormDrafts }
    /// The search is the bar's button once she has a form, a consent or a draft (F1s).
    var showsSearch: Bool { FormsLibrarySections.showsSearch(formCount: yours.count, draftCount: drafts.count) }
    /// What F1 lists, by section, with the search applied (`FormsLibrarySections`).
    var sections: FormsLibrarySections {
        FormsLibrarySections.make(active: yours, drafts: drafts, query: showsSearch ? query : "")
    }
    var archivedCount: Int { forms.archived.count }
    /// She has no form: known only once they were read.
    var isEmpty: Bool { hasLoaded && yours.isEmpty && drafts.isEmpty }
    /// She has forms and her plan ended: everything reads, nothing is made.
    var planEnded: Bool { access.hasEnded(ownsForms: !forms.forms.isEmpty) }
    /// The answers could not be counted: said once, over the list, never as zero.
    var countsFailed: Bool { responses?.countsFailed ?? false }
    var templates: [FormTemplate] { forms.templates(for: professions(), localization: localization) }
    /// Every template of the library, for the gallery's profession filter (A20a).
    var allTemplates: [FormTemplate] { forms.allTemplates(localization: localization) }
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

    /// Changes when an answer is kept or reviewed anywhere, so "To see" reads again.
    var revision: Int { responses?.revision ?? 0 }
    /// Without Pro her own forms only read: their rows say so.
    var isReadOnly: Bool { planEnded }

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
        await loadWaiting()
        await loadHealthVersion()
    }

    /// "Try again" on the counts.
    func recount() {
        Task { await responses?.load() }
    }

    // MARK: - Actions

    /// "New form" (F1, A20a): the gallery with Blank first, or the builder at once when there is no template.
    func createForm() {
        host.openGallery(kind: .questions, templates: allTemplates, professions: professions())
    }

    /// "New consent" (F1): the same gallery for consents, or the consent editor at once when there is no template.
    func createConsent() {
        host.openGallery(kind: .consent, templates: allTemplates, professions: professions())
    }

    /// One of her forms: its page.
    func open(_ form: CustomForm) {
        host.route = .page(formID: form.formID)
    }

    func actions(for form: CustomForm) -> FormActions {
        FormActions(
            test: form.kind == .questions ? { [host] in host.test(form) } : nil, edit: { [host] in host.edit(form) },
            duplicate: { [host] in host.duplicate(form) }, archive: { [weak self] in self?.archive(form) },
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
            try await archiving.archive(formID: form.formID)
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

    /// Faces only for the first ones: the rest are in Clients, on To see.
    static let waitingLimit = 12

    func loadWaiting() async {
        guard let responses, let clients else { return waiting = [] }
        var rows: [FormAnswerRow] = []
        for response in responses.newResponses.prefix(Self.waitingLimit) {
            // A client who could not be read has no face to show; the answer still counts on its form's row.
            guard let name = try? await clients.client(id: response.clientID)?.name else { continue }
            rows.append(FormAnswerRow.make(
                response, clientName: name, form: forms.version(response.version, of: response.formID)
            ))
        }
        waiting = rows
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
