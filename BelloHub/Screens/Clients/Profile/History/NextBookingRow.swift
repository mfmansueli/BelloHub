//
//  NextBookingRow.swift
//  BelloHub
//

import SwiftUI

/// Her next booking, the first line of History (H3): the agenda's dot, the service, the time and its state. Opens the
/// appointment (reschedule, message, cancel), CLI-07.
struct NextBookingRow: View {
    let appointment: Appointment
    let formatters: Formatters
    let now: Date
    var isLast = false
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationLink(value: AgendaRoute.appointment(id: appointment.id)) {
            TimelineRow(
                day: formatters.dayNumber(appointment.startsAt), month: formatters.monthShort(appointment.startsAt),
                date: formatters.recentDate(appointment.startsAt, now: now), dot: .area(.agenda), isLast: isLast
            ) {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text(verbatim: appointment.serviceName)
                        .font(Typography.bodyStrong)
                        .foregroundStyle(Palette.ink)
                    Text(spoken: "\(state.resolved(in: locale)) · \(formatters.time(appointment.startsAt))",
                         locale: locale)
                        .font(Typography.meta)
                        .foregroundStyle(Palette.ink2)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            }
            .frame(minHeight: Spacing.touchTarget, alignment: .top)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("clientRecord.info.next.openHint"))
        .accessibilityIdentifier("clientProfile.next")
    }

    private var state: LocalizedStringResource {
        appointment.status == .confirmed ? "clientProfile.next.confirmed" : "clientProfile.next.booked"
    }
}
