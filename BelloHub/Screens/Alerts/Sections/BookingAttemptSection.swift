//
//  BookingAttemptSection.swift
//  BelloHub
//

import SwiftUI

/// "Tried to book" on Alerts (JOURNEY-07): a client she paused tried her page. Each row says who, what and when, and
/// why the page said no; Message opens a text without the booking page (the message sheet knows the pause), and
/// Start the count again (or Allow online booking again) opens the client's no-show history, where the reset asks
/// first. Done puts the row away until the client tries again.
struct BookingAttemptSection: View {
    let alerts: [BookingAttemptAlert]
    let formatters: Formatters
    let onSeen: (String) -> Void
    let onMessage: (UUID) -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        SectionHeader(title: "alerts.section.attempts").motionRow()
        AlertListCard(
            items: alerts, limit: AlertListLimit.rows, seeAllIdentifier: "alerts.attempt.seeAll", row: row
        )
    }

    private func row(_ alert: BookingAttemptAlert) -> some View {
        let attempt = alert.attempt
        return AlertRow(
            icon: .alert, area: .agenda, title: Text(title(attempt).localized(in: locale)),
            message: Text(spoken: details(attempt), locale: locale), identifier: "alerts.attempt.\(attempt.id)"
        ) {
            if let clientID = alert.clientID {
                MailboxButtonPair {
                    Button {
                        onSeen(attempt.id)
                        onMessage(clientID)
                    } label: { Text("alerts.activity.message") }
                        .buttonStyle(.belloTertiary)
                        .accessibilityIdentifier("alerts.attempt.\(attempt.id).message")
                } trailing: {
                    NavigationLink(value: AgendaRoute.noShowHistory(clientID: clientID)) {
                        Text(attempt.cause == .noShows ? "noShowHistory.reset.button" : "noShowHistory.reset.title")
                    }
                    .buttonStyle(.belloTertiary)
                    .simultaneousGesture(TapGesture().onEnded { onSeen(attempt.id) })
                    .accessibilityIdentifier("alerts.attempt.\(attempt.id).reset")
                }
            }
            Button { onSeen(attempt.id) } label: { Text("alerts.mailbox.imported.done") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("alerts.attempt.\(attempt.id).done")
        }
    }

    private func title(_ attempt: BookingAttempt) -> LocalizedStringResource {
        let who = BidiIsolate.wrap(attempt.client.name)
        return LocalizedStringResource("alerts.attempt.title", defaultValue: "\(who) tried to book online")
    }

    /// The service and the time they wanted, then why the page said no, then how many tries.
    private func details(_ attempt: BookingAttempt) -> String {
        let wanted = "\(BidiIsolate.wrap(attempt.serviceName)), \(formatters.weekdayDayMonth(attempt.startsAt)), "
            + formatters.time(attempt.startsAt)
        let why: LocalizedStringResource = switch attempt.cause {
        case .noShows: "alerts.attempt.cause.noShows"
        case .stopped: "alerts.attempt.cause.stopped"
        }
        var lines = [wanted, String(localized: why.localized(in: locale))]
        if attempt.attempts > 1 {
            let tries = attempt.attempts
            lines.append(String(localized: LocalizedStringResource(
                "alerts.attempt.tries", defaultValue: "\(tries) tries"
            ).localized(in: locale)))
        }
        return lines.joined(separator: "\n")
    }
}
