//
//  FormSendClientStep.swift
//  BelloHub
//

import SwiftUI

/// "Who is it for?" (F6-para): the clients she sees now first, then all of them, with the last visit or the link still
/// open. Picking her opens her chat with the link ready (D220); the line at the bottom says so.
struct FormSendClientStep: View {
    let viewModel: FormSendViewModel

    @Environment(\.locale) private var locale
    @Environment(AgendaDigestService.self) private var digest: AgendaDigestService?
    @Environment(ProfileService.self) private var profile: ProfileService?

    var body: some View {
        ClientPickerList(recentIDs: recents.map(\.clientID), detail: detail, onPick: viewModel.pick)
            .safeAreaInset(edge: .bottom) {
                StatusLine(text: Text("formSend.who.note"), icon: .info)
                    .padding(.horizontal, Spacing.gutter)
                    .padding(.vertical, Spacing.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.bg)
                    .accessibilityIdentifier("formSend.who.note")
            }
    }

    private var recents: [FormSendRecents.Entry] {
        FormSendRecents.entries(digest?.appointments ?? [], now: viewModel.currentDate)
    }

    private func detail(_ client: Client) -> String? {
        if viewModel.hasOpenLink(client.id) {
            return words("formSend.client.hasLink")
        }
        guard let last = recents.first(where: { $0.clientID == client.id })?.lastVisit else { return nil }
        let day = formatters.recentDate(last, now: viewModel.currentDate)
        return String(localized: LocalizedStringResource(
            "formSend.client.lastVisit", defaultValue: "Last visit: \(day)"
        ).localized(in: locale))
    }

    private func words(_ resource: LocalizedStringResource) -> String {
        String(localized: resource.localized(in: locale))
    }

    private var formatters: Formatters {
        .forms(profile: profile, locale: locale)
    }
}
