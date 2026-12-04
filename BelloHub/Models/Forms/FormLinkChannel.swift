//
//  FormLinkChannel.swift
//  BelloHub
//

/// How she shared a form link. Only what she did on this iPhone: Bello Hub never knows whether the message was
/// delivered or read (the prototype's honest states).
enum FormLinkChannel: String, PersistedEnum {
    case whatsApp
    /// The Messages app opened on the client's number (D179).
    case sms
    /// The system share sheet (any other app).
    case shareSheet
    case copy

    static let fallback = FormLinkChannel.shareSheet

    /// How a send through the client's chat or the share sheet is kept on the link (D132, D179).
    init(_ sent: ClientSendChannel) {
        switch sent {
        case .whatsApp: self = .whatsApp
        case .sms: self = .sms
        case .otherApp: self = .shareSheet
        case .copied: self = .copy
        }
    }
}
