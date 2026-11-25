//
//  BookingAttentionCards.swift
//  BelloHub
//

import SwiftUI

/// The "Needs your attention" section of Alerts: link visits whose move the booking site refused, each opening the
/// visit, where she chooses another time, messages the client or keeps the time.
struct BookingAttentionCards: View {
    let alerts: BookingAttentionAlerts
    let formatters: Formatters

    @Environment(\.locale) private var locale

    var body: some View {
        SectionHeader(title: "alerts.section.attention").motionRow()
        ForEach(alerts.refusedMoves) { move in refusedCard(move).motionRow() }
    }

    private func refusedCard(_ move: BookingAttentionAlerts.RefusedMove) -> some View {
        let who = BidiIsolate.wrap(move.clientName)
        let when = "\(formatters.weekdayDayMonth(move.attemptedStart)), \(formatters.time(move.attemptedStart))"
        return AlertCard(
            icon: .alert, tone: .rose, title: Text("alerts.moveRefused.title"),
            message: Text(LocalizedStringResource(
                "alerts.moveRefused.message", defaultValue: "\(who): the move to \(when) was not accepted online."
            ).localized(in: locale)),
            identifier: "alerts.moveRefused.\(move.id.uuidString)"
        ) {
            NavigationLink(value: AgendaRoute.appointment(id: move.id)) { Text("home.next.open") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("alerts.moveRefused.\(move.id.uuidString).action")
        }
    }
}
