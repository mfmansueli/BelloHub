//
//  ArchivedFormsView.swift
//  BelloHub
//

import SwiftUI

/// The forms she archived: out of the list and the send sheet, with their answers kept. Restoring brings one
/// back; one that was never sent can be deleted.
struct ArchivedFormsView: View {
    @Environment(FormsService.self) private var forms
    @Environment(FormResponseService.self) private var responses: FormResponseService?
    @Environment(FormLinkService.self) private var links: FormLinkService?
    @Environment(ToastService.self) private var toasts: ToastService?

    var body: some View {
        ArchivedFormsContentView(
            forms: forms, host: FormsHost(forms: forms), count: { responses?.count(for: $0.formID) },
            restore: { [forms, toasts] form in
                try await forms.setArchived(false, formID: form.formID)
                toasts?.show(String(interface: LocalizedStringResource("forms.archive.restored")))
            },
            deletion: FormDeletion(forms: forms, links: links, responses: responses, toasts: toasts)
        )
    }
}
