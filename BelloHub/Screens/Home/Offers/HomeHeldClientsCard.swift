//
//  HomeHeldClientsCard.swift
//  BelloHub
//

import SwiftUI

/// Home's card once new clients who booked online wait for the plan (D61, owner 2026-11-29), in the place of "free
/// registrations used" (`RegistrationNudge.Card.held`): how many new clients want to book and what their visits are
/// worth, then "See plans" (Plan, where Bello Hub Pro is bought), "See requests" (the one request, or Alerts) and "Not
/// now", which puts it away until a new request is held. Never a client's name: the count and the sum only.
struct HomeHeldClientsCard: View {
    let held: HeldNewClients
    /// What she calls the people she serves (`HeldClientsTexts`).
    var term = ClientTerm.client
    let onSeePlans: () -> Void
    let onSeeRequests: () -> Void
    let onDismiss: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        HomeOfferCard(
            icon: .userPlus, area: .clients, title: Text(title), message: Text(message),
            identifier: "home.heldClientsCard"
        ) {
            Button(action: onSeePlans) { Text("registration.nudge.seePlans") }
                .accessibilityIdentifier("home.heldClientsCard.plansButton")
            Button(action: onSeeRequests) { Text(seeRequests) }
                .buttonStyle(.belloQuietLink)
                .accessibilityIdentifier("home.heldClientsCard.requestsButton")
            Button(action: onDismiss) { Text("registration.nudge.notNow") }
                .buttonStyle(.belloQuietLink)
                .accessibilityIdentifier("home.heldClientsCard.dismissButton")
        }
        .buttonStyle(.belloLink)
    }

    private var title: LocalizedStringResource {
        HeldClientsTexts.title(count: held.count, term: term).localized(in: locale)
    }

    private var message: LocalizedStringResource {
        HeldClientsTexts.message(value: held.valueText(locale: locale), term: term).localized(in: locale)
    }

    /// "See request" when it opens the one request, "See requests" when it opens Alerts.
    private var seeRequests: LocalizedStringResource {
        HeldClientsTexts.seeRequests(count: held.requestIDs.count).localized(in: locale)
    }
}

#if DEBUG
#Preview {
    VStack {
        HomeHeldClientsCard(
            held: HeldNewClients(requestIDs: ["a", "b"], count: 2, value: 240, currencyCode: "BRL"),
            onSeePlans: {}, onSeeRequests: {}, onDismiss: {}
        )
        HomeHeldClientsCard(
            held: HeldNewClients(requestIDs: ["a"], count: 1, value: nil, currencyCode: "BRL"),
            onSeePlans: {}, onSeeRequests: {}, onDismiss: {}
        )
    }
    .padding()
    .background(Palette.bg)
}
#endif
