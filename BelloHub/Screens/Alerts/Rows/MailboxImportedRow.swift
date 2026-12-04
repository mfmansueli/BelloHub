//
//  MailboxImportedRow.swift
//  BelloHub
//

import SwiftUI

/// One health form the phone added to a client's record: whose it is, and a way straight to its answers (D173).
/// Opening it (or "Got it") clears this row only.
struct MailboxImportedRow: View {
    let form: MailboxAlerts.Imported
    let onAction: (MailboxAlertAction) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        AlertRow(
            icon: .document, area: .forms, title: title,
            message: Text("alerts.mailbox.imported.added"),
            identifier: "alerts.mailbox.imported.\(form.id)"
        ) {
            MailboxButtonPair {
                NavigationLink(value: AgendaRoute.healthAnswer(clientID: form.clientID, formID: form.formID)) {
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
