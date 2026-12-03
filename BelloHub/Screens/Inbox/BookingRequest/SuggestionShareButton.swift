//
//  SuggestionShareButton.swift
//  BelloHub
//

import SwiftUI

/// The system share sheet with the link of a suggested time and a short note in her words (WhatsApp is one tap
/// there). Used right after the server held the time (`SuggestTimeSheet`) and later on 2.10 while the hold lasts
/// (HOME-05).
struct SuggestionShareButton: View {
    let url: URL
    let clientName: String
    let title: LocalizedStringKey
    let identifier: String

    @Environment(ProfileService.self) private var profile: ProfileService?

    var body: some View {
        ClientLinkShareButton(message: ClientLinkMessage(sentence: sentence, url: url)) {
            Label { Text(title) } icon: { Image(icon: .share) }
        }
        .buttonStyle(.belloPrimary)
        .accessibilityIdentifier(identifier)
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
