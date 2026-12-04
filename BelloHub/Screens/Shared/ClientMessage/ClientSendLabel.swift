//
//  ClientSendLabel.swift
//  BelloHub
//

import SwiftUI

/// What the main send button says (D179): "Open in WhatsApp", "Send by SMS", or the screen's own share words when the
/// share sheet is the main way. The same words as "Send one by one", so every send to one client reads alike.
struct ClientSendLabel: View {
    let main: ClientSendPlan.Main
    /// The screen's words for the share sheet ("Share link", "Send the link").
    let shareTitle: LocalizedStringKey

    var body: some View {
        switch main {
        case .chat(.whatsapp):
            Label { Text(Self.openWhatsApp) } icon: { Image(icon: .chat) }
        case .chat(.messages):
            Label { Text(Self.sendBySMS) } icon: { Image(icon: .chat) }
        case .shareSheet:
            Label { Text(shareTitle) } icon: { Image(icon: .share) }
        }
    }

    static let openWhatsApp = LocalizedStringResource(
        "sendQueue.oneByOne.openWhatsApp", defaultValue: "Open in WhatsApp"
    )
    static let sendBySMS = LocalizedStringResource("sendQueue.oneByOne.sms", defaultValue: "Send by SMS")
}
