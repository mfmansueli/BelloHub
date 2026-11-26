//
//  MailboxLikelyClient.swift
//  BelloHub
//

import SwiftUI

/// D82: an item that only looks like one of her clients (the booking's phone, or an older form's name: typed on a
/// page, never proof). The card says so (`line`), and nothing is filed until she says it is that client, or chooses
/// another one.
struct MailboxLikelyClient: View {
    let itemID: String
    let likely: MailboxAlerts.Who
    let isForm: Bool
    let onAction: (MailboxAlertAction) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        MailboxButtonPair {
            Button {
                onAction(.confirmClient(itemID: itemID, clientID: likely.clientID, isForm: isForm))
            } label: {
                Text(LocalizedStringResource(
                    "alerts.mailbox.likely.confirm", defaultValue: "It's \(BidiIsolate.wrap(likely.name))"
                ).localized(in: locale))
            }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("alerts.mailbox.\(itemID).confirmClient")
        } trailing: {
            Button { onAction(.chooseClient(itemID: itemID, isForm: isForm)) } label: {
                Text("alerts.mailbox.chooseClient")
            }
            .buttonStyle(.belloTertiary)
            .accessibilityIdentifier("alerts.mailbox.\(itemID).chooseClient")
        }
    }

    /// The card's line: who it looks like, and that she checks first.
    static func line(_ likely: MailboxAlerts.Who, locale: Locale) -> String {
        let name = BidiIsolate.wrap(likely.name)
        return LocalizedStringResource(
            "alerts.mailbox.likely",
            defaultValue: """
                Looks like \(name). Only the phone number or the name matches: check it's the right client first.
                """
        ).resolved(in: locale)
    }
}
