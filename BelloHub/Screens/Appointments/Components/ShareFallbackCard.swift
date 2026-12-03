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
            ActionLineLabel(
                text: Text("appointment.share.title"), tone: .attention, actionTitle: Text("appointment.share.button")
            )
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("appointment.share.message"))
        .accessibilityIdentifier("\(identifier).shareButton")
    }
}
