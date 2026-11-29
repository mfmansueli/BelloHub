//
//  HomeRegistrationCard.swift
//  BelloHub
//

import SwiftUI

/// Home's free-registration card (FT-12, D42), once 3 or fewer are left (`RegistrationNudge.homeCard`): how many are
/// left, that deleted clients still count, and "See plans", which opens Plan. At 0 it says the free registrations are
/// used and that everything she has stays. "Not now" puts it away for that count. Plain words, no countdown or urgency.
struct HomeRegistrationCard: View {
    let card: RegistrationNudge.Card
    let limit: Int
    let onSeePlans: () -> Void
    let onDismiss: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            IconBesideText {
                IconTile(icon: .userPlus, tint: .rose)
            } words: {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(title)
                        .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("home.registrationCard.title")
                    Text(message)
                        .font(Typography.meta).foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            // The held clients card's structure, which takes this card's place once new clients wait: the plan full
            // width, then the quiet way out under it. Side by side, the pair stacked in German and "Not now" alone at
            // the end left a taller band under its words than the card's top (w5-waiting review).
            Button(action: onSeePlans) { Text("registration.nudge.seePlans").frame(maxWidth: .infinity) }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("home.registrationCard.plansButton")
            Button(action: onDismiss) { Text("registration.nudge.notNow").frame(maxWidth: .infinity) }
                .buttonStyle(.belloTertiary)
                .accessibilityIdentifier("home.registrationCard.dismissButton")
                .textButtonsAtCardEnd()
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("home.registrationCard")
    }

    private var title: LocalizedStringResource {
        switch card {
        case .fewLeft(let remaining):
            LocalizedStringResource(
                "registration.nudge.fewLeft.title", defaultValue: "\(remaining) free registrations left"
            ).localized(in: locale)
        case .usedUp, .held:
            LocalizedStringResource(
                "registration.nudge.usedUp.title", defaultValue: "You've used your \(limit) free registrations"
            ).localized(in: locale)
        }
    }

    /// In the interface language like the title (`Text` of a resource alone reads the system's).
    private var message: LocalizedStringResource {
        let resource: LocalizedStringResource = switch card {
        case .fewLeft: "registration.nudge.fewLeft.message"
        case .usedUp, .held: "registration.nudge.usedUp.message"
        }
        return resource.localized(in: locale)
    }
}

#Preview {
    VStack {
        HomeRegistrationCard(card: .fewLeft(remaining: 3), limit: 10, onSeePlans: {}, onDismiss: {})
        HomeRegistrationCard(card: .usedUp, limit: 10, onSeePlans: {}, onDismiss: {})
    }
    .padding()
    .background(Palette.bg)
}
