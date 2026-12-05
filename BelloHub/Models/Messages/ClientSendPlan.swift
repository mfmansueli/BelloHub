//
//  ClientSendPlan.swift
//  BelloHub
//

import Foundation

/// How a message reaches ONE client (D179): her own chat opens with the text ready, so she only taps Send. WhatsApp,
/// or Messages when that is the app she used with this client last time or her region's usual one. The share sheet is
/// only "Another way", except when there is no number to open a chat on, or neither chat app opened on this iPhone:
/// then it is the main button. Pure: `ClientSendViewModel` walks it, the send queue uses the same channel rule.
enum ClientSendPlan {
    /// What the main button does.
    enum Main: Equatable, Sendable {
        /// Opens this chat app on her number, with the other one as the fallback (`MessageDispatchPlan`).
        case chat(MessagingChannel)
        case shareSheet
    }

    /// The chat app to open first for a client: the one she used with her last time, else her region's usual one. A
    /// message that went through the share sheet says nothing about her habit, so it leaves the region's.
    static func channel(remembered: MessageChannel?, region: MessagingChannel) -> MessagingChannel {
        switch remembered {
        case .whatsapp?: .whatsapp
        case .sms?: .messages
        case .share?, nil: region
        }
    }

    /// The main button: her chat when there is a number to open it on and a chat app opened before, else the share
    /// sheet.
    static func main(
        phoneE164: String?, remembered: MessageChannel?, region: MessagingChannel, chatsFailed: Bool = false
    ) -> Main {
        guard !chatsFailed, MessageLinks.digits(ofE164: phoneE164) != nil else { return .shareSheet }
        return .chat(channel(remembered: remembered, region: region))
    }

    /// The other chat app, offered under "Another way".
    static func other(than channel: MessagingChannel) -> MessagingChannel {
        channel == .whatsapp ? .messages : .whatsapp
    }

    /// What is remembered for this client after a send: only a chat that opened. A share or a copy keeps what was
    /// remembered before.
    static func remembered(_ sent: ClientSendChannel) -> MessageChannel? {
        switch sent {
        case .whatsApp: .whatsapp
        case .sms: .sms
        case .otherApp, .copied: nil
        }
    }
}
