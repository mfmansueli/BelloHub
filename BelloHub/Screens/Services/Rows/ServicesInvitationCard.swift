//
//  ServicesInvitationCard.swift
//  BelloHub
//

import SwiftUI

/// The invitation on top of Services right after setup (canvas L3, D259): her services came with the basics and no
/// value, so the list opens with the next step, not an alarm. One calm card on the surface, its title, one line and
/// "Set prices", the screen's one primary action, which sets every missing value on one screen (Set prices). Each row
/// keeps its own "No price yet" chip and still opens the editor on its value. Once she saved her prices from it the
/// card stays, without its button, and only says what else she can adjust (V4, FD-60).
///
/// Identifiers: `services.invitation`, `services.invitation.setPricesButton`.
struct ServicesInvitationCard: View {
    /// "Set prices"; nil once her prices are saved (V4): the card then keeps only its words.
    let onSetPrices: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("services.invitation.title").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(onSetPrices == nil ? "services.invitation.messageSettled" : "services.invitation.message")
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("services.invitation")
            if let onSetPrices {
                Button(action: onSetPrices) { Text("services.invitation.setPrices") }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("services.invitation.setPricesButton")
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard(cornerRadius: Radius.card)
    }
}
