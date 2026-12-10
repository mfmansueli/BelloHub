//
//  FormLinkMessage+Several.swift
//  BelloHub
//

import Foundation

/// Several links in one message (F8a, D250): one greeting, then each form or consent named on its line with its link
/// on the next, so the client's chat opens once. Nothing from the client's record is in it; the titles are hers and are
/// on the pages too. Pure.
extension FormLinkMessage {
    struct Item: Equatable, Sendable {
        /// Her form's title; empty for the health form, whose name is the app's.
        let title: String
        let isHealth: Bool
        let isConsent: Bool
        /// Nil in the preview, before the links exist.
        var link: URL?
    }

    /// One item is the one-link message, word for word; two or more share one greeting.
    static func several(
        clientName: String, professionalName: String, items: [Item], localization: AppLocalization
    ) -> String {
        if items.count == 1, let item = items.first {
            let words = sentence(
                clientName: clientName, professionalName: professionalName, formTitle: item.title,
                isHealth: item.isHealth, isConsent: item.isConsent, localization: localization
            )
            guard let link = item.link else { return words }
            return ClientLinkText.appendOnOwnLine(ClientLinkText.text(link), to: words)
        }
        let isolate = { (text: String) in localization.isRightToLeft ? BidiIsolate.wrap(text) : text }
        let client = isolate(firstName(clientName))
        let sender = isolate(firstName(professionalName))
        let greeting = LocalizedStringResource(
            "formLink.message.several",
            defaultValue: """
            Hi \(client)! This is \(sender), with a few things for you. Each one opens in your browser, with nothing \
            to install, and only I can see what you send:
            """
        ).resolved(in: localization.locale)
        let lines = items.map { item in
            let name = label(of: item, isolate: isolate, localization: localization)
            guard let link = item.link else { return name }
            return ClientLinkText.appendOnOwnLine(ClientLinkText.text(link), to: name)
        }
        return ([greeting] + lines).joined(separator: "\n\n")
    }

    /// "Your health form", "“Skin cleansing”, to read and sign", "“Aftercare check”, to answer".
    private static func label(
        of item: Item, isolate: (String) -> String, localization: AppLocalization
    ) -> String {
        if item.isHealth {
            return LocalizedStringResource("formLink.message.item.health", defaultValue: "Your health form")
                .resolved(in: localization.locale)
        }
        let title = isolate(item.title)
        let resource = item.isConsent
            ? LocalizedStringResource("formLink.message.item.consent", defaultValue: "“\(title)”, to read and sign")
            : LocalizedStringResource("formLink.message.item.form", defaultValue: "“\(title)”, to answer")
        return resource.resolved(in: localization.locale)
    }

    private static func firstName(_ name: String) -> String {
        name.split(separator: " ").first.map(String.init) ?? name
    }
}
