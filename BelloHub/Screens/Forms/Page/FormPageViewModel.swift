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
    var deleting: RemovalRequest<CustomForm>?
    /// She deleted it: the page leaves.
    private(set) var isDeleted = false
    let formID: UUID
    let answers: FormAnswersViewModel
    let linkList: FormLinksViewModel
    let host: FormsHost
    /// F6 (D251): the services that suggest this consent; empty for a form of questions.
    private(set) var suggestingServices: [Service] = []

    private let forms: FormsService
    private let deletion: FormDeletion
    private let archiving: FormArchiving
    private let services: (any AgendaRepository)?
    private let locale: Locale

    init(
        formID: UUID, forms: FormsService, responses: FormResponseService?, links: FormLinkService?,
        clients: (any ClientRepository)?, toasts: ToastService?, services: (any AgendaRepository)? = nil,
        locale: Locale = .current
    ) {
        self.formID = formID
        self.services = services
        self.locale = locale
        self.forms = forms
        archiving = FormArchiving(forms: forms, links: links, toasts: toasts)
        deletion = FormDeletion(forms: forms, links: links, responses: responses, toasts: toasts)
        host = FormsHost(forms: forms)
        linkList = FormLinksViewModel(formID: formID, links: links, clients: clients)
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
    /// Answered (signed), waiting and expired (F6); nil until the links were read.
    var usage: FormUsage? {
        guard linkList.hasLoaded else { return nil }
        return FormUsage.make(
            kind: form?.kind, answers: answers.count(.all), linkStates: linkList.shown.map(\.state)
        )
    }

    // MARK: - Loading

    func load() async {
        errorMessage = nil
        do {
            try await forms.load()
        } catch {
            errorMessage = String(interface: LocalizedStringResource("forms.error.load"))
        }
        await linkList.load()
        await answers.load()
        await loadServices()
    }

    /// A read that fails lists none: the page itself still works.
    func loadServices() async {
        guard form?.kind == .consent, let services else {
            suggestingServices = []
            return
        }
        let all = (try? await services.services()) ?? []
        suggestingServices = ConsentServiceRules.suggesting(formID, in: all, locale: locale)
    }

    func reload() {
        Task { await load() }
    }

    // MARK: - Actions

    var actions: FormActions? {
        guard let form else { return nil }
        return FormActions(
            test: form.kind == .questions ? { [host] in host.test(form) } : nil, edit: { [host] in host.edit(form) },
            duplicate: { [host] in host.duplicate(form) }, archive: { [weak self] in self?.setArchived(true) },
            delete: deletion.canDelete(form) ? { [weak self] in self?.deleting = .delete(form) } : nil
        )
    }

    func setArchived(_ isArchived: Bool) {
        Task { await setArchivedNow(isArchived) }
    }

    func setArchivedNow(_ isArchived: Bool) async {
        do {
            if isArchived {
                try await archiving.archive(formID: formID)
            } else {
                try await archiving.restore(formID: formID)
            }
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
