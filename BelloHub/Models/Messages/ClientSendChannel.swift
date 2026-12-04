//
//  ClientSendChannel.swift
//  BelloHub
//

/// How a message to one client left this iPhone, as far as the app can know (D179). Never "delivered" or "read":
/// the app only knows which app she opened.
enum ClientSendChannel: Equatable, Sendable {
    /// Her WhatsApp chat opened with the text ready, or she picked WhatsApp in the share sheet.
    case whatsApp
    /// The Messages app opened on her number with the text ready (SMS or iMessage).
    case sms
    /// She picked another app in the share sheet.
    case otherApp
    /// She copied the text.
    case copied

    /// The chat `MessageService` opened.
    init(opened: MessageChannel) {
        switch opened {
        case .whatsapp: self = .whatsApp
        case .sms: self = .sms
        case .share: self = .otherApp
        }
    }
}
