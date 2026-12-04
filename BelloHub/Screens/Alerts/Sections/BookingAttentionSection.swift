//
//  BookingAttentionSection.swift
//  BelloHub
//

import SwiftUI

/// The "Needs your attention" section of Alerts: link visits whose move the booking site refused, and online bookings
/// that overlap a visit she added by hand, each opening the visit she can move.
struct BookingAttentionSection: View {
    let alerts: BookingAttentionAlerts
    let formatters: Formatters

    @Environment(\.locale) private var locale

    var body: some View {
        SectionHeader(title: "alerts.section.attention").motionRow()
        AlertListCard(items: items) { item in
            switch item {
            case .refusedMove(let move): refusedRow(move)
            case .overlap(let overlap): overlapRow(overlap)
            }
        }
    }

    private enum Item: Identifiable {
        case refusedMove(BookingAttentionAlerts.RefusedMove)
        case overlap(BookingAttentionAlerts.Overlap)

        var id: String {
            switch self {
            case .refusedMove(let move): "refused.\(move.id.uuidString)"
            case .overlap(let overlap): "overlap.\(overlap.id)"
            }
        }
    }

    private var items: [Item] {
        alerts.refusedMoves.map(Item.refusedMove) + alerts.overlaps.map(Item.overlap)
    }

    private func overlapRow(_ overlap: BookingAttentionAlerts.Overlap) -> some View {
        let who = BidiIsolate.wrap(overlap.clientName)
        let when = "\(formatters.weekdayDayMonth(overlap.startsAt)), \(formatters.time(overlap.startsAt))"
        return AlertRow(
            icon: .calendar, area: .agenda, title: Text("alerts.overlap.title"),
            message: Text(spoken: LocalizedStringResource(
                "alerts.overlap.message",
                defaultValue: """
                \(who) booked \(when) online, at the same time as a visit you added. Reschedule one of them.
                """
            ), locale: locale),
            identifier: "alerts.overlap.\(overlap.id)",
            opening: .route(.appointment(id: overlap.appointmentID), hint: Text("home.next.open"))
        )
    }

    private func refusedRow(_ move: BookingAttentionAlerts.RefusedMove) -> some View {
        let who = BidiIsolate.wrap(move.clientName)
        let when = "\(formatters.weekdayDayMonth(move.attemptedStart)), \(formatters.time(move.attemptedStart))"
        return AlertRow(
            icon: .alert, area: .agenda, title: Text("alerts.moveRefused.title"),
            message: Text(spoken: LocalizedStringResource(
                "alerts.moveRefused.message",
                defaultValue: "\(who): your booking page did not accept the move to \(when)."
            ), locale: locale),
            identifier: "alerts.moveRefused.\(move.id.uuidString)",
            opening: .route(.appointment(id: move.id), hint: Text("home.next.open"))
        )
    }
}
