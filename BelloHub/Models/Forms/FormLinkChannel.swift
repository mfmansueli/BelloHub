//
//  FormLinkChannel.swift
//  BelloHub
//

/// How she shared a form link. Only what she did on this iPhone: Bello Hub never knows whether the message was
/// delivered or read (the prototype's honest states).
enum FormLinkChannel: String, PersistedEnum {
    case whatsApp
    /// The system share sheet (Messages, Mail, any app).
    case shareSheet
    case copy

    static let fallback = FormLinkChannel.shareSheet
}
