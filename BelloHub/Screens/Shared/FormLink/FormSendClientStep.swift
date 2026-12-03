//
//  FormSendClientStep.swift
//  BelloHub
//

import SwiftUI

/// Who the form is for: the clients she sees now first, then all of them, with the last visit or the link still open.
struct FormSendClientStep: View {
    let viewModel: FormSendViewModel

    @Environment(\.locale) private var locale
    @Environment(AgendaDigestService.self) private var digest: AgendaDigestService?
    @Environment(ProfileService.self) private var profile: ProfileService?

    var body: some View {
        ClientPickerList(recentIDs: recents.map(\.clientID), detail: detail, onPick: viewModel.pick)
    }

    private var recents: [FormSendRecents.Entry] {
        FormSendRecents.entries(digest?.appointments ?? [], now: viewModel.currentDate)
    }

    private func detail(_ client: Client) -> ClientPickerList.Detail? {
        if viewModel.hasOpenLink(client.id) {
            return ClientPickerList.Detail(text: words("formSend.client.hasLink"), chip: "formLink.step.waiting")
        }
        guard let last = recents.first(where: { $0.clientID == client.id })?.lastVisit else { return nil }
        let day = formatters.recentDate(last, now: viewModel.currentDate)
        return ClientPickerList.Detail(text: String(localized: LocalizedStringResource(
            "formSend.client.lastVisit", defaultValue: "Last visit: \(day)"
        ).localized(in: locale)))
    }

    private func words(_ resource: LocalizedStringResource) -> String {
        String(localized: resource.localized(in: locale))
    }

    private var formatters: Formatters {
        .forms(profile: profile, locale: locale)
    }
}
