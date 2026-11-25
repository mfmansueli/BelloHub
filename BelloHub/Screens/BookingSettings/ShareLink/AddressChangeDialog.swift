//
//  AddressChangeDialog.swift
//  BelloHub
//

import SwiftUI

/// "Change your booking address?" before the address of a published page changes (SET-05, `AddressChangeRule`): old
/// links and printed QR codes keep working for `AddressChangeRule.redirectDays` and take clients to the new address.
struct AddressChangeDialog: ViewModifier {
    @Binding var isPresented: Bool
    let onConfirm: () -> Void

    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content.confirmationDialog(
            Text("shareLink.change.title"), isPresented: $isPresented, titleVisibility: .visible
        ) {
            Button("shareLink.change.confirm", action: onConfirm)
                .accessibilityIdentifier("shareLink.changeConfirmButton")
            Button("common.cancel", role: .cancel) {}
        } message: {
            Text(message)
        }
    }

    /// The default is the English master's "other" form; the catalog carries every plural form.
    private var message: LocalizedStringResource {
        let days = AddressChangeRule.redirectDays
        return LocalizedStringResource(
            "shareLink.change.message",
            defaultValue: """
            Links and QR codes you already shared keep working for \(days) days and take clients to your new \
            address. After that, only the new address works.
            """
        ).localized(in: locale)
    }
}
