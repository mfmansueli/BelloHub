//
//  FormLinkMessage.swift
//  BelloHub
//

import Foundation

/// The message that takes a form link to a client: who it is from, which form it is and that it opens in the browser,
/// in the language of her messages. The form's title is hers and is on the page too; nothing from the client's record
/// is in it. Pure.
enum FormLinkMessage {
    struct Input: Equatable, Sendable {
        let clientName: String
        let professionalName: String
        /// Her form's title; empty for the health form, whose name is the app's.
        let formTitle: String
        let isHealth: Bool
        let link: URL
        /// A consent to sign (D188 G), not a form to answer.
        var isConsent = false
    }

    static func message(_ input: Input, localization: AppLocalization) -> ClientLinkMessage {
        ClientLinkMessage(
            sentence: sentence(
                clientName: input.clientName, professionalName: input.professionalName, formTitle: input.formTitle,
                isHealth: input.isHealth, isConsent: input.isConsent, localization: localization
            ), url: input.link
        )
    }

    /// The words alone, for the preview before the link exists.
    static func sentence(
        clientName: String, professionalName: String, formTitle: String, isHealth: Bool, isConsent: Bool = false,
        localization: AppLocalization
    ) -> String {
        let isolate = { (text: String) in localization.isRightToLeft ? BidiIsolate.wrap(text) : text }
        let client = isolate(first(clientName))
        let sender = isolate(first(professionalName))
        if isConsent {
            return LocalizedStringResource(
                "formLink.message.consent",
                defaultValue: """
                Hi \(client)! This is \(sender), with “\(isolate(formTitle))” for you to read and sign. It opens \
                in your browser, with nothing to install, and only I can see your signature:
                """
            ).resolved(in: localization.locale)
        }
        let sentence = isHealth
            ? LocalizedStringResource(
                "formLink.message.health",
                defaultValue: """
                Hi \(client)! This is \(sender), with your health form to fill in. It opens in your browser, with \
                nothing to install, and only I can read your answers:
                """
            )
            : LocalizedStringResource(
                "formLink.message.form",
                defaultValue: """
                Hi \(client)! This is \(sender), with a form for you to answer: “\(isolate(formTitle))”. It \
                opens in your browser, with nothing to install, and only I can read your answers:
                """
            )
        return sentence.resolved(in: localization.locale)
    }

    private static func first(_ name: String) -> String {
        name.split(separator: " ").first.map(String.init) ?? name
    }
}
