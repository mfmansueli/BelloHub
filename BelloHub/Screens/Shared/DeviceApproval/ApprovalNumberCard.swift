//
//  ApprovalNumberCard.swift
//  BelloHub
//

import SwiftUI

/// The number to compare in its own card, centered, with its one line under it (K4, K8, K20, FD-41): the card says
/// "look at this", the line says what to do with it. The new iPhone and the one that approves show the same card.
struct ApprovalNumberCard<Footer: View>: View {
    let number: String
    var isExpired = false
    @ViewBuilder var footer: Footer

    var body: some View {
        VStack(spacing: Spacing.sm) {
            ApprovalNumber(number: number, isExpired: isExpired)
            footer
                .font(Typography.footnote).foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.lg)
        .frame(maxWidth: .infinity)
        .belloCard()
    }
}
