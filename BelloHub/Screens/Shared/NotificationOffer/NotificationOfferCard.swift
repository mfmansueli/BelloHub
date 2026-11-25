//
//  NotificationOfferCard.swift
//  BelloHub
//

import SwiftUI

/// The offer to turn notifications on, with the same words wherever it appears (Home's "Today", the booking page
/// settings, Share your link): what she gets, and the button that shows the system dialog. Only the content: Home
/// shows it as a row of its "Today" card, the booking page screens frame it as a card (`NotificationOfferSection`).
struct NotificationOfferCard: View {
    /// The identifier of the button.
    let buttonIdentifier: String
    let onTurnOn: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("onb.permissions.notifications.title").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
            Text("onb.permissions.notifications.text").font(Typography.meta).foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: onTurnOn) { Text("onb.permissions.notifications.allow") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier(buttonIdentifier)
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
