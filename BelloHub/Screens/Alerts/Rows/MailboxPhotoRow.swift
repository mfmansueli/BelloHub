//
//  MailboxPhotoRow.swift
//  BelloHub
//

import SwiftUI

/// D206: a photo a client sent from the booking page that waits for her. For her client for sure: "Use the new
/// photo?", the same question her record asks (`ClientPhotoOfferLine`), with Use and Not now. For a client it only
/// looks like (an unproven phone, D82): "Is this {client}?", with "Yes, it's {client}" and Not now, as the booking's
/// own question asks (`UnprovenBookingsCard`); nothing is kept until she says yes. Not now lets the photo go (it
/// leaves the server).
struct MailboxPhotoRow: View {
    let photo: MailboxAlerts.Photo
    let onAction: (MailboxAlertAction) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        AlertRow(
            icon: .image, area: .clients, title: title, message: message,
            identifier: "alerts.photo.\(photo.id)"
        ) {
            MailboxButtonPair {
                if photo.isSure {
                    Button { onAction(.usePhoto(itemID: photo.id)) } label: { Text("clientRecord.photoOffer.use") }
                        .buttonStyle(.belloSecondary)
                        .accessibilityIdentifier("alerts.photo.\(photo.id).use")
                } else {
                    Button { onAction(.confirmPhoto(itemID: photo.id)) } label: {
                        Text(LocalizedStringResource(
                            "alerts.identity.yes", defaultValue: "Yes, it's \(BidiIsolate.wrap(photo.who.name))"
                        ).localized(in: locale))
                    }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("alerts.photo.\(photo.id).confirm")
                }
            } trailing: {
                Button { onAction(.dismissPhoto(itemID: photo.id)) } label: { Text("clientRecord.photoOffer.notNow") }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("alerts.photo.\(photo.id).notNow")
            }
        }
    }

    private var title: Text {
        guard !photo.isSure else { return Text("clientRecord.photoOffer.title") }
        let client = BidiIsolate.wrap(photo.who.name)
        return Text(
            spoken: LocalizedStringResource("alerts.identity.title", defaultValue: "Is this \(client)?"), locale: locale
        )
    }

    private var message: Text {
        guard photo.isSure else { return Text("alerts.photo.likely") }
        let name = BidiIsolate.wrap(photo.who.name)
        return Text(
            spoken: LocalizedStringResource(
                "alerts.photo.message", defaultValue: "\(name) sent a new photo from your booking page."
            ),
            locale: locale
        )
    }
}
