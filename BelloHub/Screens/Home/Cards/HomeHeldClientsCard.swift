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
        VStack(alignment: .leading, spacing: Spacing.sm) {
            IconBesideText {
                IconTile(icon: .userPlus, area: .clients)
            } words: {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(title)
                        .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("home.heldClientsCard.title")
                    Text(message)
                        .font(Typography.meta).foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("home.heldClientsCard.message")
                }
            }
            // Home's one primary action is "New appointment": the card keeps the registration card's styles, the plan
            // first and full width, the two quieter ways out side by side under it (a third button alone on its row
            // left a band of empty card, w5-waiting screenshots).
            Button(action: onSeePlans) { Text("registration.nudge.seePlans").frame(maxWidth: .infinity) }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("home.heldClientsCard.plansButton")
            FittingRow(fillsWidth: true) {
                Button(action: onSeeRequests) { Text(seeRequests).frame(maxWidth: .infinity) }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("home.heldClientsCard.requestsButton")
                Button(action: onDismiss) { Text("registration.nudge.notNow").frame(maxWidth: .infinity) }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("home.heldClientsCard.dismissButton")
            }
            .textButtonsAtCardEnd()
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.heldClientsCard")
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
