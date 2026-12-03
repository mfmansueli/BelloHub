//
//  MailboxAlertCards.swift
//  BelloHub
//

import SwiftUI

/// The "From your clients" section of Alerts: the health forms added since she last looked (one card each, naming the
/// client and opening her health section), check-ins and copy or deletion requests the phone opened from the sealed
/// mailbox, and the items that could not be opened or matched. A card that knows its client leads to the next step
/// (her record, a reaction note, a check visit, a message, her export or the deletion of her data); every card ends
/// with the action that clears it and acknowledges it on the server (`MailboxAlerts`). The client's own words (her
/// note, the name and phone she typed) are shown as she wrote them, inside the app only, never on the lock screen.
struct MailboxAlertCards: View {
    let alerts: MailboxAlerts
    let formatters: Formatters
    let onAction: (MailboxAlertAction) -> Void

    var body: some View {
        SectionHeader(title: "alerts.section.fromClients").motionRow()
        ForEach(alerts.imported) { form in
            MailboxImportedCard(form: form, onAction: onAction)
                .id(AlertsFocus.mailboxItem(id: form.id).anchor)
                .motionRow()
        }
        ForEach(alerts.items) { item in
            card(item)
                .id(AlertsFocus.mailboxItem(id: item.id).anchor)
                .motionRow()
        }
    }

    @ViewBuilder
    private func card(_ item: MailboxAlerts.Item) -> some View {
        switch item {
        case .checkin:
            MailboxCheckinCard(item: item, formatters: formatters, onAction: onAction)
        case .dataRequest:
            MailboxRequestCard(item: item, formatters: formatters, onAction: onAction)
        case .unopened(let id):
            AlertCard(
                icon: .alert, area: .rest, title: Text("alerts.mailbox.unopened.title"),
                message: Text("alerts.mailbox.unopened.message"), identifier: "alerts.mailbox.\(id)"
            ) {
                Button { onAction(.resolve(item)) } label: { Text("alerts.mailbox.dismiss") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("alerts.mailbox.\(id).action")
            }
        case .unmatched:
            MailboxUnmatchedCard(item: item, onAction: onAction)
        }
    }
}

extension MailboxAlerts.Who {
    /// Her first name, for "Message Ana".
    var firstName: String {
        name.split(separator: " ").first.map(String.init) ?? name
    }
}
