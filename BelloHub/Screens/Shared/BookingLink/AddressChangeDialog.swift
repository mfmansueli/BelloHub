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
        content.anchoredConfirmation(title, isPresented: $isPresented) {
            Button("shareLink.change.confirm", action: onConfirm)
                .accessibilityIdentifier("shareLink.changeConfirmButton")
            Button("common.cancel", role: .cancel) {}
        }
    }

    /// The question, then how long the old links keep working: all in the title, because iOS draws a confirmation's
    /// message in a grey under 4.5:1 and she must read this before choosing (D365, FD-77).
    private var title: Text {
        let question = String(localized: LocalizedStringResource("shareLink.change.title").localized(in: locale))
        return Text(verbatim: "\(question)\n\(String(localized: redirectNotice))")
    }

    /// The default is the English master's "other" form; the catalog carries every plural form.
    private var redirectNotice: LocalizedStringResource {
        let days = AddressChangeRule.redirectDays
        return LocalizedStringResource(
            "shareLink.change.message",
            defaultValue: """
            Links and QR codes you shared keep working for \(days) days. After that, only the new link works.
            """
        ).localized(in: locale)
    }
}
