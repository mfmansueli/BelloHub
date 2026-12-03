//
//  HomePendingRow.swift
//  BelloHub
//

import SwiftUI

/// One line of Home's "Today" (routine-a item 4), the same on the card and on the full list "See all" pushes: booking
/// requests open Alerts, where they are answered; reminders and unfinished visits open the follow-up queue on their
/// filter; the notification offer asks the system only when she taps it.
struct HomePendingRow: View {
    let item: HomePending.Item
    let formatters: Formatters
    let onBookingRequests: () -> Void
    let onTurnOnNotifications: () -> Void

    var body: some View {
        switch item {
        case .bookingRequests(let count):
            Button(action: onBookingRequests) {
                HomeCountRow(
                    icon: .calendar, area: .agenda, title: Text("home.today.requests"),
                    subtitle: Text("home.today.requests.subtitle"), count: formatters.number(count)
                )
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("home.today.requests")
        case .waitlist(let count):
            NavigationLink(value: AgendaRoute.waitlist) {
                HomeCountRow(
                    icon: .clock, area: .agenda, title: Text("home.today.waitlist"),
                    subtitle: Text("home.today.waitlist.subtitle"), count: formatters.number(count)
                )
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("home.today.waitlist")
        case .reminders(let count):
            NavigationLink(value: AgendaRoute.followUps(.reminders)) {
                HomeCountRow(
                    icon: .chat, area: .messages, title: Text("home.today.reminders"), count: formatters.number(count)
                )
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("home.today.reminders")
        case .unfinishedVisits(let count):
            NavigationLink(value: AgendaRoute.followUps(.visits)) {
                HomeCountRow(
                    icon: .document, area: .clients, title: Text("home.today.unfinished"),
                    count: formatters.number(count)
                )
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("home.today.unfinished")
        case .notifications:
            // The system dialog is only asked from this button, once a visit is coming or her page is online and the
            // reason is clear (`NotificationOffer`).
            NotificationOfferCard(buttonIdentifier: "home.today.notificationsButton", onTurnOn: onTurnOnNotifications)
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("home.today.notifications")
        }
    }
}
