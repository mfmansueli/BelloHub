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

    /// "Hi Ana! That time does not work for me. Could you come at this one instead?", in the language of her messages.
    private var sentence: String {
        let localization = profile?.profile.flatMap { AppLocalization(rawValue: $0.appLocaleID) } ?? .en
        let name = localization.isRightToLeft ? BidiIsolate.wrap(firstName) : firstName
        return LocalizedStringResource(
            "bookingRequest.suggest.shareMessage",
            defaultValue: "Hi \(name)! That time does not work for me. Could you come at this one instead?"
        ).resolved(in: localization.locale)
    }

    private var firstName: String {
        clientName.split(separator: " ").first.map(String.init) ?? clientName
    }
}
