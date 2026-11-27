//
//  BookingRequestAlertCard.swift
//  BelloHub
//

import SwiftUI

/// A booking request waiting for her answer on Alerts (2.4): who asks for which time, and what 2.10 would say before
/// she opens it: a request made without the code ("Not verified") and until when it waits (HOME-09). Review opens
/// 2.10.
struct BookingRequestAlertCard: View {
    let booking: IncomingBooking
    let formatters: Formatters

    @Environment(\.locale) private var locale

    var body: some View {
        let who = BidiIsolate.wrap(booking.client.name)
        let when = "\(formatters.weekdayDayMonth(booking.startsAt)), \(formatters.time(booking.startsAt))"
        let asks = LocalizedStringResource("alerts.request.message", defaultValue: "\(who) asks for \(when).")
            .resolved(in: locale)
        AlertCard(
            icon: .calendar, tone: booking.pendingReason == .noShowLimit ? .rose : .sage,
            title: Text("alerts.request.title"),
            message: Text(spoken: ([asks] + facts).joined(separator: " "), locale: locale),
            identifier: "alerts.request.\(booking.id)"
        ) {
            NavigationLink(value: AgendaRoute.bookingRequest(id: booking.id)) { Text("alerts.request.action") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("alerts.request.\(booking.id).action")
        }
    }

    private var facts: [String] {
        var facts: [String] = []
        if UnverifiedRequestBadge.make(for: booking) != nil {
            facts.append(LocalizedStringResource("alerts.request.unverified").resolved(in: locale))
        }
        if let expires = booking.pendingExpiresAt {
            let until = formatters.dateTime(expires)
            facts.append(LocalizedStringResource("alerts.request.expires", defaultValue: "Answer by \(until).")
                .resolved(in: locale))
        }
        return facts
    }
}
