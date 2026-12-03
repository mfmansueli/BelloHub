//
//  SuggestionAlertCard.swift
//  BelloHub
//

import SwiftUI

/// HOME-05: a time she suggested instead of a request is still held for the client. Open leads to 2.10, where the
/// link can be sent again until the hold expires.
struct SuggestionAlertCard: View {
    let suggestion: InboxAlerts.Suggestion
    let formatters: Formatters

    @Environment(\.locale) private var locale

    var body: some View {
        let who = BidiIsolate.wrap(suggestion.clientName)
        let when = "\(formatters.weekdayDayMonth(suggestion.startsAt)), \(formatters.time(suggestion.startsAt))"
        let until = formatters.time(suggestion.expiresAt)
        AlertCard(
            icon: .clock, area: .agenda,
            title: Text(spoken: LocalizedStringResource(
                "alerts.suggestion.title", defaultValue: "Time suggested to \(who)"
            ), locale: locale),
            message: Text(spoken: LocalizedStringResource(
                "alerts.suggestion.message", defaultValue: "\(when). Held until \(until)."
            ), locale: locale),
            identifier: "alerts.suggestion.\(suggestion.id)"
        ) {
            NavigationLink(value: AgendaRoute.bookingRequest(id: suggestion.id)) { Text("home.next.open") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("alerts.suggestion.\(suggestion.id).action")
        }
    }
}
