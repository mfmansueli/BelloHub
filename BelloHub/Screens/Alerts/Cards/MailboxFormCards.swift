//
//  MailboxFormCards.swift
//  BelloHub
//

import SwiftUI

/// One health form the phone added to a client's record: whose it is, and a way straight to her health section.
/// Opening it (or "Got it") clears this card only.
struct MailboxImportedCard: View {
    let form: MailboxAlerts.Imported
    let onAction: (MailboxAlertAction) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        AlertCard(
            icon: .document, tone: .sage, title: title,
            message: Text("alerts.mailbox.imported.added"),
            identifier: "alerts.mailbox.imported.\(form.id)"
        ) {
            MailboxButtonPair {
                NavigationLink(value: AgendaRoute.clientHealth(clientID: form.clientID)) {
                    Text("alerts.mailbox.imported.open")
                }
                .buttonStyle(.belloSecondary)
                .simultaneousGesture(TapGesture().onEnded { onAction(.importSeen(id: form.id)) })
                .accessibilityIdentifier("alerts.mailbox.imported.\(form.id).open")
            } trailing: {
                Button { onAction(.importSeen(id: form.id)) } label: { Text("alerts.mailbox.imported.done") }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("alerts.mailbox.imported.\(form.id).action")
            }
        }
    }

    private var title: Text {
        guard let name = form.name else { return Text("alerts.mailbox.imported.title") }
        return Text(LocalizedStringResource(
            "alerts.mailbox.imported.from", defaultValue: "Health form from \(BidiIsolate.wrap(name))"
        ).localized(in: locale))
    }
}

/// A sealed item that opened but matched no client yet. A health form can go into the record of the client she
/// chooses now; dismissing it asks first, because the form is then gone from the server for good.
struct MailboxUnmatchedCard: View {
    let item: MailboxAlerts.Item
    let onAction: (MailboxAlertAction) -> Void

    @State private var confirmsDismiss = false

    var body: some View {
        if case .unmatched(let id, let isForm) = item {
            AlertCard(
                icon: .document, tone: .peach, title: Text("alerts.mailbox.unmatched.title"),
                message: Text(isForm ? "alerts.mailbox.unmatched.chooseMessage" : "alerts.mailbox.unmatched.message"),
                identifier: "alerts.mailbox.\(id)"
            ) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    if isForm {
                        Button { onAction(.chooseClient(itemID: id, isForm: true)) } label: {
                            Text("alerts.mailbox.chooseClient")
                        }
                        .buttonStyle(.belloSecondary)
                        .accessibilityIdentifier("alerts.mailbox.\(id).chooseClient")
                    }
                    Button { confirmsDismiss = true } label: { Text("alerts.mailbox.dismiss") }
                        .buttonStyle(isForm ? .belloTertiary : .belloSecondary)
                        .accessibilityIdentifier("alerts.mailbox.\(id).action")
                }
            }
            .confirmationDialog(
                Text("alerts.mailbox.dismiss.title"), isPresented: $confirmsDismiss, titleVisibility: .visible
            ) {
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
