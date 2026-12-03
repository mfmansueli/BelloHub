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
    }

    static func message(_ input: Input, localization: AppLocalization) -> ClientLinkMessage {
        let isolate = { (text: String) in localization.isRightToLeft ? BidiIsolate.wrap(text) : text }
        let client = isolate(first(input.clientName))
        let sender = isolate(first(input.professionalName))
        let sentence = input.isHealth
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
                Hi \(client)! This is \(sender), with a form for you to answer: “\(isolate(input.formTitle))”. It \
                opens in your browser, with nothing to install, and only I can read your answers:
                """
            )
        return ClientLinkMessage(sentence: sentence.resolved(in: localization.locale), url: input.link)
    }

    private static func first(_ name: String) -> String {
        name.split(separator: " ").first.map(String.init) ?? name
    }
}
