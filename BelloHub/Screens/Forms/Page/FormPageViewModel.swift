//
//  FormPageViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// A saved form's own page: sending it, its answers, its links, testing and editing, with the rest in the menu.
@MainActor
@Observable
final class FormPageViewModel {
    private(set) var errorMessage: String?
    var archiving: CustomForm?
    var deleting: RemovalRequest<CustomForm>?
    /// She deleted it: the page leaves.
    private(set) var isDeleted = false
    let formID: UUID
    let answers: FormAnswersViewModel
    let host: FormsHost

    private let forms: FormsService
    private let links: FormLinkService?
    private let toasts: ToastService?
    private let deletion: FormDeletion

    init(
        formID: UUID, forms: FormsService, responses: FormResponseService?, links: FormLinkService?,
        clients: (any ClientRepository)?, toasts: ToastService?
    ) {
        self.formID = formID
        self.forms = forms
        self.links = links
        self.toasts = toasts
        deletion = FormDeletion(forms: forms, links: links, responses: responses, toasts: toasts)
        host = FormsHost(forms: forms)
        answers = FormAnswersViewModel(formID: formID, forms: forms, responses: responses, clients: clients)
    }

    // MARK: - State

    var form: CustomForm? { forms.form(formID) }
    var hasLoaded: Bool { forms.hasLoaded }
    var access: FormsAccess { forms.currentAccess }
    /// Her Pro ended: everything reads, and Send says when it comes back.
    var isLocked: Bool { access.hasEnded(ownsForms: true) }
    /// She changed it and has not saved: Edit says so and goes on from there.
    var hasDraft: Bool { forms.draft(for: formID) != nil }
    /// Nil while the links are not read: never shown as none.
    var linkCount: Int? {
        guard let links, links.hasLoaded else { return nil }
        return links.links(ofForm: formID).count
    }
    var waitingLinks: Int? {
        guard let links, links.hasLoaded else { return nil }
        return links.links(ofForm: formID).count { !links.state(of: $0).isClosed }
    }

    // MARK: - Loading

    func load() async {
        errorMessage = nil
        do {
            try await forms.load()
        } catch {
            errorMessage = String(interface: LocalizedStringResource("forms.error.load"))
        }
        await links?.load()
        await answers.load()
    }

    func reload() {
        Task { await load() }
    }

    // MARK: - Actions

    var actions: FormActions? {
        guard let form else { return nil }
        return FormActions(
            test: { [host] in host.test(form) }, edit: { [host] in host.edit(form) },
            duplicate: { [host] in host.duplicate(form) }, archive: { [weak self] in self?.archiving = form },
            delete: deletion.canDelete(form) ? { [weak self] in self?.deleting = .delete(form) } : nil
        )
    }

    func openLinks(of form: CustomForm) -> Int {
        guard let links else { return 0 }
        return links.links(ofForm: form.formID).count { links.state(of: $0).isOpen }
    }

    func setArchived(_ isArchived: Bool) {
        Task { await setArchivedNow(isArchived) }
    }

    func setArchivedNow(_ isArchived: Bool) async {
        do {
            try await forms.setArchived(isArchived, formID: formID)
            let toast: LocalizedStringResource = isArchived ? "forms.archive.done" : "forms.archive.restored"
            toasts?.show(String(interface: toast))
        } catch {
            errorMessage = String(interface: LocalizedStringResource("forms.error.save"))
        }
    }

    func delete(_ form: CustomForm) {
        Task { await deleteNow(form) }
    }

    func deleteNow(_ form: CustomForm) async {
        errorMessage = await deletion.delete(form)
        isDeleted = errorMessage == nil
    }
}
