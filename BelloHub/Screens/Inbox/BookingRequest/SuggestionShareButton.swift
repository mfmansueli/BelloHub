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

    @Environment(\.locale) private var locale

    var body: some View {
        ShareLink(item: url, message: Text(shareMessage)) {
            Label { Text(title) } icon: { Image(icon: .share) }
        }
        .buttonStyle(.belloPrimary)
        .accessibilityIdentifier(identifier)
    }

    /// "Hi Ana! That time does not work for me. Could you come at this one instead?"
    private var shareMessage: LocalizedStringResource {
        LocalizedStringResource(
            "bookingRequest.suggest.shareMessage",
            defaultValue: """
            Hi \(BidiIsolate.wrap(firstName))! That time does not work for me. Could you come at this one instead?
            """
        ).localized(in: locale)
    }

    private var firstName: String {
        clientName.split(separator: " ").first.map(String.init) ?? clientName
    }
}
