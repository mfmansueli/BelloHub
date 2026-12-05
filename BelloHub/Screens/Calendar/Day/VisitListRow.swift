//
//  VisitListRow.swift
//  BelloHub
//

import SwiftUI

/// An appointment as a moment of a line (D166), as Home's rest of today: its time, the dot of the agenda, the client,
/// the service, and a chip only when something is not normal (not confirmed, at the client's, something to remember).
/// Used where the timeline cannot hold readable text (the day and the week at accessibility text sizes). One link, one
/// VoiceOver element, with the same menu as a block on the timeline.
struct VisitListRow: View {
    let appointment: Appointment
    let clientName: String
    let text: CalendarVisitText
    /// What she wrote to remember for this visit (`VisitRemindersReader`).
    var reminder: String?
    /// The last of its day: the line ends.
    var isLast = false
    let onReschedule: () -> Void
    let onCancel: () -> Void

    var body: some View {
        NavigationLink(value: AgendaRoute.appointment(id: appointment.id)) {
            AgendaMoment(
                start: appointment.startsAt, span: text.span(appointment),
                dot: appointment.status.holdsTime ? .area(.agenda) : .quiet, isLast: isLast,
                formatters: text.formatters
            ) {
                words
            }
        }
        .buttonStyle(.belloRow)
        .accessibilityLabel(Text(verbatim: text.accessibilityLabel(
            withAttentionFor: appointment, clientName: clientName, reminder: reminder
        )))
        .accessibilityIdentifier("calendar.visit.\(appointment.id.uuidString)")
        .rotorStop(appointment.id.uuidString)
        .contextMenu {
            // A completed visit or a no-show is history: no menu brings it back to "booked".
            if AppointmentTransitions.canMoveOrCancel(appointment) {
                Button(action: onReschedule) { Text("calendar.visit.reschedule") }
                    .accessibilityIdentifier("calendar.visit.menu.reschedule")
                Button(role: .destructive, action: onCancel) { Text("calendar.visit.cancel") }
                    .accessibilityIdentifier("calendar.visit.menu.cancel")
            }
        }
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: clientName).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
            Text(verbatim: appointment.serviceName).font(Typography.meta).foregroundStyle(Palette.ink2)
            if appointment.status != .confirmed || appointment.isHomeVisit || reminder != nil {
                FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.xs, wrapsLongChildren: true) {
                    if appointment.status != .confirmed { AppointmentStatusChip(status: appointment.status) }
                    if appointment.isHomeVisit { HomeVisitChip() }
                    if reminder != nil { RememberChip() }
                }
                .padding(.top, Spacing.xxs)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}
