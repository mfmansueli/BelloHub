//
//  View+FormDeleteDialog.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// Asks before deleting a form that was never sent.
    func formDeleteDialog(
        _ request: Binding<RemovalRequest<CustomForm>?>, anchor: ConfirmationAnchor = .control,
        onConfirm: @escaping (CustomForm) -> Void
    ) -> some View {
        removalDialog(
            request, anchor: anchor,
            title: { _, _ in Text("forms.delete.title") },
            message: { _, _ in Text("forms.delete.message") },
            identifier: "forms.delete.confirm",
            onConfirm: { form, _ in onConfirm(form) }
        )
    }
}
