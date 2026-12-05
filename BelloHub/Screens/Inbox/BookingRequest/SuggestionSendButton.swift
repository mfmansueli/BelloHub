//
//  SuggestionSendButton.swift
//  BelloHub
//

import SwiftUI

/// Sends the link of a suggested time, with a short note in her words, straight to the person who asked (D179): her
/// WhatsApp chat (or Messages) opens on the number she typed on the booking page, with the text ready; the share sheet
/// is "Another way". Used right after the server held the time (`SuggestTimeSheet`) and later on 2.10 while the hold
/// lasts (HOME-05).
struct SuggestionSendButton: View {
    let url: URL
    let clientName: String
    let recipient: ClientSendRecipient?
    let title: LocalizedStringKey
    /// Prefixes the ids of "Another way" (`ClientSendControls`).
    let screen: String
    let identifier: String

    @Environment(ProfileService.self) private var profile: ProfileService?

    var body: some View {
        ClientSendButton(
            text: ClientLinkMessage(sentence: sentence, url: url).text, recipient: recipient,
            template: "suggestTime", shareTitle: title, screen: screen, identifier: identifier
        )
    }

    /// Who it is for and what the link opens, in the language of her messages.
    private var sentence: String {
        let localization = profile?.profile.flatMap { AppLocalization(rawValue: $0.appLocaleID) } ?? .en
        let name = localization.isRightToLeft ? BidiIsolate.wrap(firstName) : firstName
        return LocalizedStringResource(
            "bookingRequest.suggest.shareMessage",
            defaultValue: """
            Hi \(name)! I can't do the time you asked for, but I have another one. You can see it and book it here:
            """
        ).resolved(in: localization.locale)
    }

    private var firstName: String {
        clientName.split(separator: " ").first.map(String.init) ?? clientName
    }
}
