//
//  ClientRecordActionsMenu.swift
//  BelloHub
//

import SwiftUI

/// The record's ⋯ menu (D128): what she does to the record as a whole, out of the way. Edit, New appointment, Message,
/// Call when there is a number, New treatment plan, Send form and Send your booking link for a client never seen
/// (D142c); then, apart, Log a reaction and Export record. Message and Call are here as well as on the cover, because
/// once a tab folds the cover away the menu is the way to reach them (D175). "Send form" is one hook: today it sends
/// the health form; FORMS-B/C swap in the form picker there, and nothing else changes.
struct ClientRecordActionsMenu: View {
    let onEdit: () -> Void
    let onBook: () -> Void
    let onNewPlan: () -> Void
    /// Opens WhatsApp or Messages with the text (D14); with no phone, the sheet shares it another way (CLI-21).
    let onMessage: () -> Void
    /// Nil hides Call: there is no number to call.
    var onCall: (() -> Void)?
    let onSendForm: () -> Void
    /// Nil hides "Send your booking link".
    var onSendBookingLink: (() -> Void)?
    let onIncident: () -> Void
    let onExport: () -> Void

    var body: some View {
        Menu {
            item("clientRecord.menu.edit", icon: .pencil, id: "clientRecord.menu.edit", action: onEdit)
            item("clientRecord.menu.book", icon: .calendar, id: "clientRecord.menu.book", action: onBook)
            item("clientProfile.message", icon: .chat, id: "clientRecord.menu.message", action: onMessage)
            if let onCall {
                item("clientProfile.call", icon: .phone, id: "clientRecord.menu.call", action: onCall)
            }
            item("clientRecord.menu.newPlan", icon: .layers, id: "clientRecord.menu.newPlan", action: onNewPlan)
            item("clientRecord.menu.sendForm", icon: .document, id: "clientRecord.menu.sendForm", action: onSendForm)
            if let onSendBookingLink {
                item(
                    "clientRecord.next.sendLink", icon: .link, id: "clientRecord.menu.sendLink",
                    action: onSendBookingLink
                )
            }
            Divider()
            item("clientProfile.record.incident", icon: .alert, id: "clientRecord.menu.incident", action: onIncident)
            item("clientProfile.record.export", icon: .share, id: "clientRecord.menu.export", action: onExport)
        } label: {
            Image(icon: .ellipsis)
        }
        .accessibilityLabel(Text("clientRecord.menu.label"))
        .accessibilityIdentifier("clientRecord.menu")
    }

    private func item(
        _ title: LocalizedStringKey, icon: Icon, id: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label { Text(title) } icon: { Image(icon: icon) }
        }
        .accessibilityIdentifier(id)
    }
}
