//
//  ClientRecordActionsMenu.swift
//  BelloHub
//

import SwiftUI

/// The record's ⋯ menu (D128): what she does to the record as a whole, out of the way. Edit, New appointment, New
/// treatment plan, Send form; then, apart, Log a reaction and Export record. "Send form" is one hook: today it sends
/// the health form; FORMS-B/C swap in the form picker there, and nothing else changes.
struct ClientRecordActionsMenu: View {
    let onEdit: () -> Void
    let onBook: () -> Void
    let onNewPlan: () -> Void
    let onSendForm: () -> Void
    let onIncident: () -> Void
    let onExport: () -> Void

    var body: some View {
        Menu {
            item("clientRecord.menu.edit", icon: .pencil, id: "clientRecord.menu.edit", action: onEdit)
            item("clientRecord.menu.book", icon: .calendar, id: "clientRecord.menu.book", action: onBook)
            item("clientRecord.menu.newPlan", icon: .repeatArrows, id: "clientRecord.menu.newPlan", action: onNewPlan)
            item("clientRecord.menu.sendForm", icon: .document, id: "clientRecord.menu.sendForm", action: onSendForm)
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
