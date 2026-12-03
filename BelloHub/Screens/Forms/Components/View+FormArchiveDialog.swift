//
//  View+FormArchiveDialog.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// Asks before archiving: what stays, and what the open links do.
    func formArchiveDialog(
        _ form: Binding<CustomForm?>, anchor: ConfirmationAnchor = .control, openLinks: @escaping (CustomForm) -> Int,
        onConfirm: @escaping (CustomForm) -> Void
    ) -> some View {
        anchoredConfirmation(Text("forms.archive.title"), item: form, anchor: anchor) { form in
            Button { onConfirm(form) } label: { Text("forms.action.archive") }
                .accessibilityIdentifier("forms.archive.confirm")
            Button(role: .cancel) {} label: { Text("common.cancel") }
        } message: { form in
            Text(FormsWording.archiveMessage(openLinks: openLinks(form)))
        }
    }
}
