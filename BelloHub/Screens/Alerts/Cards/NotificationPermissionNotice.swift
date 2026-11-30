//
//  NotificationPermissionNotice.swift
//  BelloHub
//

import SwiftUI

/// The strip at the top of Alerts while notifications are not on: asking once (the system dialog), or pointing to
/// Settings after a refusal, since the system never asks again. It says what she gets and that no name ever appears on
/// the lock screen. D125: something to do that blocks nothing, so one action line (the whole row is the button) in
/// place of a sage card with a button under it; the row keeps the button's identifier.
struct NotificationPermissionNotice: View {
    let notice: AlertsViewModel.PermissionNotice
    let onTurnOn: () -> Void
    let onOpenSettings: () -> Void

    var body: some View {
        switch notice {
        case .none:
            EmptyView()
        case .ask:
            line(
                title: "alerts.permission.ask.title", message: "alerts.permission.ask.message",
                action: "alerts.permission.ask.action", identifier: "alerts.permission.turnOn", perform: onTurnOn
            )
        case .denied:
            line(
                title: "alerts.permission.denied.title", message: "alerts.permission.denied.message",
                action: "alerts.permission.denied.action", identifier: "alerts.permission.settings",
                perform: onOpenSettings
            )
        }
    }

    private func line(
        title: LocalizedStringKey, message: LocalizedStringKey, action: LocalizedStringKey, identifier: String,
        perform: @escaping () -> Void
    ) -> some View {
        ActionLine(
            text: Text(title), actionTitle: Text(action), identifier: identifier, hint: Text(message), action: perform
        )
    }
}
