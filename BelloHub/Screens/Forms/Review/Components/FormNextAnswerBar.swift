//
//  FormNextAnswerBar.swift
//  BelloHub
//

import SwiftUI

/// The next answer that waits for her, in the bar once this one is reviewed (D163, F1).
struct FormNextAnswerBar: View {
    let clientID: UUID
    let clientName: String
    let action: () -> Void

    @ScaledMetric(relativeTo: .body) private var avatarSize: CGFloat = 40

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.row) {
                PhotoAvatar(name: clientName, ownerID: clientID, size: avatarSize)
                VStack(alignment: .leading, spacing: 0) {
                    Text("formReview.next").font(Typography.footnote).foregroundStyle(Palette.ink2)
                    Text(verbatim: clientName).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(icon: .forward).iconFont(13, weight: .semibold).foregroundStyle(Palette.ink2)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Spacing.xs)
            .contentShape(Rectangle())
            .accessibilityElement(children: .combine)
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("formReview.next")
    }
}
