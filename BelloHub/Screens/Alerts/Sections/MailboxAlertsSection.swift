//
//  MailboxAlertsSection.swift
//  BelloHub
//

import SwiftUI

/// The "From your clients" section of Alerts: the health forms added since she last looked (one row each, naming the
/// client and opening her health section), check-ins and copy or deletion requests the phone opened from the sealed
/// mailbox, the items that could not be opened or matched, and the photos clients sent that wait for her (D206). A row
/// that knows its client leads to the next step (her record, a reaction note, a check visit, a message, her export or
/// the deletion of her data); every row ends with the action that clears it and acknowledges it on the server
/// (`MailboxAlerts`). The client's own words (her note, the name and phone she typed) are shown as she wrote them,
/// inside the app only, never on the lock screen.
struct MailboxAlertsSection: View {
    let alerts: MailboxAlerts
    let formatters: Formatters
    let onAction: (MailboxAlertAction) -> Void

    var body: some View {
        SectionHeader(title: "alerts.section.fromClients").motionRow()
        AlertListCard(items: entries) { entry in
            row(entry)
                // The scroll's anchor: the card gives its rows ids of their own.
                .background(alignment: .top) {
                    Color.clear.frame(height: 0).id(AlertsFocus.mailboxItem(id: entry.itemID).anchor)
                        .accessibilityHidden(true)
                }
        }
    }

    private enum Entry: Identifiable {
        case imported(MailboxAlerts.Imported)
        case item(MailboxAlerts.Item)
        case photo(MailboxAlerts.Photo)

        var itemID: String {
            switch self {
            case .imported(let form): form.id
            case .item(let item): item.id
            case .photo(let photo): photo.id
            }
        }

        var id: String {
            switch self {
            case .imported: "imported.\(itemID)"
            case .item: "item.\(itemID)"
            case .photo: "photo.\(itemID)"
            }
        }
    }

    private var entries: [Entry] {
        alerts.imported.map(Entry.imported) + alerts.items.map(Entry.item) + alerts.photos.map(Entry.photo)
    }

    @ViewBuilder
    private func row(_ entry: Entry) -> some View {
        switch entry {
        case .imported(let form): MailboxImportedRow(form: form, onAction: onAction)
        case .item(let item): row(item)
        case .photo(let photo): MailboxPhotoRow(photo: photo, onAction: onAction)
        }
    }

    @ViewBuilder
    private func row(_ item: MailboxAlerts.Item) -> some View {
        switch item {
        case .checkin:
            MailboxCheckinRow(item: item, formatters: formatters, onAction: onAction)
        case .dataRequest:
            MailboxRequestRow(item: item, formatters: formatters, onAction: onAction)
        case .unopened(let id):
            AlertRow(
                icon: .alert, area: .rest, title: Text("alerts.mailbox.unopened.title"),
                message: Text("alerts.mailbox.unopened.message"), identifier: "alerts.mailbox.\(id)"
            ) {
                Button { onAction(.resolve(item)) } label: { Text("alerts.mailbox.dismiss") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("alerts.mailbox.\(id).action")
            }
        case .unmatched:
            MailboxUnmatchedRow(item: item, onAction: onAction)
        }
    }
}

extension MailboxAlerts.Who {
    /// Her first name, for "Message Ana".
    var firstName: String {
        name.split(separator: " ").first.map(String.init) ?? name
    }
}
