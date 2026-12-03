//
//  MailboxUnmatchedCard.swift
//  BelloHub
//

import SwiftUI

/// A sealed item that opened but matched no client yet. A health form can go into the record of the client she
/// chooses now, or of the one it looks like once she says so (D82: a typed phone or name is never filed by itself);
/// dismissing it asks first, because the form is then gone from the server for good.
struct MailboxUnmatchedCard: View {
    let item: MailboxAlerts.Item
    let onAction: (MailboxAlertAction) -> Void

    @State private var confirmsDismiss = false
    @Environment(\.locale) private var locale

    var body: some View {
        if case .unmatched(let id, let isForm, let likely) = item {
            AlertCard(
                icon: .document, area: isForm ? .forms : .messages, title: Text("alerts.mailbox.unmatched.title"),
                message: message(isForm: isForm, likely: likely),
                identifier: "alerts.mailbox.\(id)"
            ) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    if isForm, let likely {
                        MailboxLikelyClient(itemID: id, likely: likely, isForm: true, onAction: onAction)
                    } else if isForm {
                        Button { onAction(.chooseClient(itemID: id, isForm: true)) } label: {
                            Text("alerts.mailbox.chooseClient")
                        }
                        .buttonStyle(.belloSecondary)
                        .accessibilityIdentifier("alerts.mailbox.\(id).chooseClient")
                    }
                    // The first step of a deletion for good: the dialog on it is the confirmation.
                    Button(role: .destructive) { confirmsDismiss = true } label: { Text("alerts.mailbox.dismiss") }
                        .buttonStyle(.belloDestructive)
                        .accessibilityIdentifier("alerts.mailbox.\(id).action")
                        .anchoredConfirmation(Text("alerts.mailbox.dismiss.title"), isPresented: $confirmsDismiss) {
                            Button(role: .destructive) { onAction(.resolve(item)) } label: {
                                Text("alerts.mailbox.dismiss.confirm")
                            }
                            .accessibilityIdentifier("alerts.mailbox.\(id).dismissConfirm")
                            Button(role: .cancel) {} label: { Text("common.cancel") }
                        } message: {
                            Text("alerts.mailbox.dismiss.message")
                        }
                }
            }
        }
    }

    private func message(isForm: Bool, likely: MailboxAlerts.Who?) -> Text {
        if let likely { return Text(spoken: MailboxLikelyClient.line(likely, locale: locale), locale: locale) }
        return Text(isForm ? "alerts.mailbox.unmatched.chooseMessage" : "alerts.mailbox.unmatched.message")
    }
}
