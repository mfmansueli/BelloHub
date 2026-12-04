//
//  FormArchiving.swift
//  BelloHub
//

import Foundation

/// Archiving a form at once, the same from its page and the library (D163, F2): no question, because Undo is in the
/// toast and Restore stays in the archive. What the question used to warn about, the links that still work, is said in
/// the toast.
@MainActor
struct FormArchiving {
    let forms: FormsService
    let links: FormLinkService?
    let toasts: ToastService?

    /// Throws when nothing was written.
    func archive(formID: UUID) async throws {
        let openLinks = links.map { links in
            links.links(ofForm: formID).count { links.state(of: $0).isOpen }
        } ?? 0
        try await forms.setArchived(true, formID: formID)
        let done: LocalizedStringResource = openLinks > 0
            ? LocalizedStringResource(
                "forms.archive.doneLinks", defaultValue: "Form archived. \(openLinks) open links keep working."
            )
            : "forms.archive.done"
        toasts?.show(String(interface: done), action: ToastAction(.undo) { [self] in
            Task { try? await restore(formID: formID) }
        })
    }

    func restore(formID: UUID) async throws {
        try await forms.setArchived(false, formID: formID)
        toasts?.show(String(interface: LocalizedStringResource("forms.archive.restored")))
    }
}
