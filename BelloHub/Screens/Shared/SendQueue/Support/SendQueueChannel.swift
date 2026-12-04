//
//  SendQueueChannel.swift
//  BelloHub
//

import Foundation

/// Which app a send-queue message opens first for one client: the one she used with that client last time, else her
/// region's usual one (`RegionPreset`). The row's button and the sheet's main button say it ("Send" for WhatsApp,
/// "SMS" for Messages). Pure.
enum SendQueueChannel {
    static func preferred(remembered: MessageChannel?, region: MessagingChannel) -> MessagingChannel {
        switch remembered {
        case .whatsapp?: .whatsapp
        case .sms?: .messages
        case .share?, nil: region
        }
    }
}
