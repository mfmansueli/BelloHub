//
//  ShareFallbackCard.swift
//  BelloHub
//

import SwiftUI

/// When neither WhatsApp nor Messages could open, the message is still one tap from leaving: the system share sheet
/// (copy, mail, any app she has). Shown in place of "it is ready in WhatsApp", never as a surprise popup. Level 2
/// (D125): one row with the action word at its end, the look of `ActionLine`, whose whole row is the share link.
struct ShareFallbackCard: View {
    let text: String
    var identifier = "message.shareFallback"

    var body: some View {
        ShareLink(item: text) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
                Circle()
                    .fill(NoticeTone.attention.mark)
                    .frame(width: Spacing.sm, height: Spacing.sm)
                    .accessibilityHidden(true)
                LabelValueLayout(spacing: Spacing.sm, lineSpacing: Spacing.xxs) {
                    Text("appointment.share.title")
                        .font(Typography.footnoteStrong)
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("appointment.share.button")
                        .font(Typography.footnoteStrong)
                        .foregroundStyle(Palette.roseText)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, Spacing.row)
            .padding(.vertical, Spacing.sm)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                    .strokeBorder(Palette.hairline, lineWidth: 1)
            }
            .contentShape(RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("appointment.share.message"))
        .accessibilityIdentifier("\(identifier).shareButton")
    }
}
