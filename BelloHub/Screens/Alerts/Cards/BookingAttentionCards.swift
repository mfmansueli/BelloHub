//
//  BookingAttentionCards.swift
//  BelloHub
//

import SwiftUI

/// The "Needs your attention" section of Alerts: link visits whose move the booking site refused, and online bookings
/// that overlap a visit she added by hand, each opening the visit she can move.
struct BookingAttentionCards: View {
    let alerts: BookingAttentionAlerts
    let formatters: Formatters

    @Environment(\.locale) private var locale

    var body: some View {
        SectionHeader(title: "alerts.section.attention").motionRow()
        ForEach(alerts.refusedMoves) { move in refusedCard(move).motionRow() }
        ForEach(alerts.overlaps) { overlap in overlapCard(overlap).motionRow() }
    }

    private func overlapCard(_ overlap: BookingAttentionAlerts.Overlap) -> some View {
        let who = BidiIsolate.wrap(overlap.clientName)
        let when = "\(formatters.weekdayDayMonth(overlap.startsAt)), \(formatters.time(overlap.startsAt))"
        return AlertCard(
            icon: .calendar, area: .agenda, title: Text("alerts.overlap.title"),
            message: Text(spoken: LocalizedStringResource(
                "alerts.overlap.message",
                defaultValue: """
                \(who) booked \(when) online, at the same time as a visit you added. Reschedule one of them.
                """
            ), locale: locale),
            identifier: "alerts.overlap.\(overlap.id)"
        ) {
            NavigationLink(value: AgendaRoute.appointment(id: overlap.appointmentID)) { Text("home.next.open") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("alerts.overlap.\(overlap.id).action")
        }
    }

    private func refusedCard(_ move: BookingAttentionAlerts.RefusedMove) -> some View {
        let who = BidiIsolate.wrap(move.clientName)
        let when = "\(formatters.weekdayDayMonth(move.attemptedStart)), \(formatters.time(move.attemptedStart))"
        return AlertCard(
            icon: .alert, area: .agenda, title: Text("alerts.moveRefused.title"),
            message: Text(spoken: LocalizedStringResource(
                "alerts.moveRefused.message",
                defaultValue: "\(who): your booking page did not accept the move to \(when)."
            ), locale: locale),
            identifier: "alerts.moveRefused.\(move.id.uuidString)"
        ) {
            NavigationLink(value: AgendaRoute.appointment(id: move.id)) { Text("home.next.open") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("alerts.moveRefused.\(move.id.uuidString).action")
        }
    }
}
