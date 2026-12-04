//
//  FormLinkMenu.swift
//  BelloHub
//

import SwiftUI

/// The menu of a link that still opens (D163, F4): copy it, share it again, or turn it off, which is asked first.
struct FormLinkMenu: View {
    let viewModel: FormSendViewModel

    @State private var confirmsCancel = false
    @Environment(\.locale) private var locale

    var body: some View {
        Menu {
            Button(action: viewModel.copy) {
                Label { Text("formLink.copy.label") } icon: { Image(icon: .copy) }
            }
            .disabled(viewModel.message == nil)
            .accessibilityIdentifier("formLink.menu.copy")
            Button(action: viewModel.share) {
                Label {
                    Text(viewModel.linkState == .created ? "formLink.share" : "formLink.shareAgain")
                } icon: { Image(icon: .share) }
            }
            .disabled(viewModel.message == nil)
            .accessibilityIdentifier("formLink.menu.share")
            Divider()
            Button(role: .destructive) { confirmsCancel = true } label: {
                Label { Text("formLink.cancel") } icon: { Image(icon: .close) }
            }
            .accessibilityIdentifier("formLink.cancelButton")
        } label: {
            Image(icon: .ellipsis)
        }
        .disabled(viewModel.isWorking)
        .accessibilityLabel(Text("formLink.menu"))
        .accessibilityIdentifier("formLink.menu")
        // On the menu, not its item: the item is gone once the menu closes.
        .anchoredConfirmation(Text("formLink.cancel.confirmTitle"), isPresented: $confirmsCancel) {
            Button(role: .destructive, action: viewModel.cancelLink) { Text("formLink.cancel.confirm") }
                .accessibilityIdentifier("formLink.cancelConfirmButton")
            Button(role: .cancel) {} label: { Text("formLink.cancel.keep") }
        } message: {
            Text(message)
        }
    }

    private var message: LocalizedStringResource {
        let firstName = BidiIsolate.wrap(viewModel.client?.firstName ?? "")
        return LocalizedStringResource(
            "formLink.cancel.confirmMessage", defaultValue: "\(firstName) can no longer answer with it."
        ).localized(in: locale)
    }
}
