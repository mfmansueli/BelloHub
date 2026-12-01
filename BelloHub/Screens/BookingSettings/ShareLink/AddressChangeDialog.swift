//
//  AddressChangeDialog.swift
//  BelloHub
//

import SwiftUI

/// "Change your booking address?" before the address of a published page changes (SET-05, `AddressChangeRule`): old
/// links and printed QR codes keep working for `AddressChangeRule.redirectDays` and take clients to the new address.
/// It goes on the Save button that asks, so the question opens from it (`anchoredConfirmation`).
struct AddressChangeDialog: ViewModifier {
    @Binding var isPresented: Bool
    let onConfirm: () -> Void

    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content.anchoredConfirmation(Text("shareLink.change.title"), isPresented: $isPresented) {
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
            Links and QR codes you shared keep working for \(days) days. After that, only the new link works.
            """
        ).localized(in: locale)
    }
}
