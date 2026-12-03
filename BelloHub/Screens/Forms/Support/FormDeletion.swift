//
//  FormDeletion.swift
//  BelloHub
//

import Foundation

/// Deleting a form that was never sent, the same from its page, the library and the archive: whether it is offered
/// (`CustomFormRules.canDelete`; what could not be read hides it) and doing it. The vault checks again as it deletes.
@MainActor
struct FormDeletion {
    let forms: FormsService
    let links: FormLinkService?
    let responses: FormResponseService?
    let toasts: ToastService?

    func canDelete(_ form: CustomForm) -> Bool {
        let answers = responses.flatMap { $0.countsFailed ? nil : $0.count(for: form.formID) }
        return CustomFormRules.canDelete(
            versions: forms.versions(of: form.formID), links: links?.linkCount(ofForm: form.formID), answers: answers
        )
    }

    /// What to say when it was not deleted; nil when it was.
    func delete(_ form: CustomForm) async -> String? {
        do {
            try await forms.delete(formID: form.formID)
            toasts?.show(String(interface: LocalizedStringResource("forms.delete.done")))
            return nil
        } catch {
            return String(interface: LocalizedStringResource("forms.delete.failed"))
        }
    }
}
