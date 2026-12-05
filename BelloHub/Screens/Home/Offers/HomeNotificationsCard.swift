//
//  HomeNotificationsCard.swift
//  BelloHub
//

import SwiftUI

/// Home's offer to turn notifications on, with the words of `NotificationOfferCard`. The system dialog is only asked
/// from its button, once a visit is coming or her page is online and the reason is clear (`NotificationOffer`).
struct HomeNotificationsCard: View {
    let onTurnOn: () -> Void

    var body: some View {
        HomeOfferCard(
            icon: .bell, area: .messages, title: Text("onb.permissions.notifications.title"),
            message: Text("onb.permissions.notifications.text"), identifier: "home.today.notifications"
        ) {
            Button(action: onTurnOn) { Text("onb.permissions.notifications.allow") }
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("home.today.notificationsButton")
        }
    }
}
