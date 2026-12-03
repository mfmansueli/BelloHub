//
//  VisitBlock.swift
//  BelloHub
//

import SwiftUI

/// A visit drawn on the timeline: its time, the client and the service, on the wash of its status with a bar on the
/// leading edge. One button, one VoiceOver element that reads client, service, day, time and status. The same block
/// serves the day view (full text) and the week grid (the client's name only, because a column is narrow). A visit the
/// booking page refused or never received carries a badge (WORK-20), said in its VoiceOver label too. A visit with
/// something to remember from the client's last visit carries "Remember" in the day view (D118); VoiceOver reads the
/// note itself.
struct VisitBlock: View {
    enum Density {
        case full
        /// The week grid: a column about 48 pt wide, so only the first name and a 24 pt minimum instead of 44.
        case compact
    }

    let appointment: Appointment
    let clientName: String
    let density: Density
    let text: CalendarVisitText
    /// What she wrote to remember for this visit at the client's previous one (`VisitRemindersReader`).
    var reminder: String?
    /// The block's width in the week grid, which decides how much of the name it shows (`WeekBlockGeometry`).
    var compactWidth: CGFloat = .infinity
    let onReschedule: () -> Void
    let onCancel: () -> Void
    @Environment(\.differentiatesWithoutColor) private var differentiatesWithoutColor

    var body: some View {
        let style = CalendarVisitStyle.style(for: appointment.status)
        NavigationLink(value: AgendaRoute.appointment(id: appointment.id)) {
            HStack(spacing: 0) {
                Rectangle().fill(CalendarVisitStyle.accent(for: appointment.status))
                    .frame(width: density == .full ? 4 : 3)
                    .accessibilityHidden(true)
                content(style)
                    .padding(.horizontal, density == .full ? Spacing.row : Spacing.xs)
                    .padding(.vertical, density == .full ? Spacing.sm : Spacing.xxs)
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .overlay(alignment: .topTrailing) { if CalendarVisitText.attention(of: appointment) != nil { badge } }
            .background(style.background)
            .clipShape(RoundedRectangle(
                cornerRadius: density == .full ? Radius.control : Radius.block, style: .continuous
            ))
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityLabel(
            Text(verbatim: text.accessibilityLabel(
                withAttentionFor: appointment, clientName: clientName, reminder: reminder
            ))
        )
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

    /// The amber mark of a visit that needs her: the appointment says what and offers the step.
    private var badge: some View {
        Image(systemName: "exclamationmark.circle.fill")
            .iconFont(density == .full ? 15 : 10, weight: .semibold)
            .foregroundStyle(Palette.amberText)
            .padding(density == .full ? Spacing.xs : 1)
            .accessibilityHidden(true)
            .accessibilityIdentifier("calendar.visit.badge")
    }

    private var showsSymbol: Bool {
        CalendarVisitStyle.showsSymbol(for: appointment.status, differentiatesWithoutColor: differentiatesWithoutColor)
    }

    @ViewBuilder
    private func content(_ style: StatusStyle) -> some View {
        switch density {
        case .full:
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                HStack(spacing: Spacing.xs) {
                    // The status rides on the wash and the bar, and on a shape where colour alone is not enough.
                    if showsSymbol { statusSymbol(style) }
                    // The time comes first: the marks after it take what is left (Arabic once cut it to "11:0…").
                    Text(verbatim: text.span(appointment))
                        .font(Typography.footnoteStrong).foregroundStyle(style.foreground)
                        .layoutPriority(1)
                    // D116: a timeline block has no room for the "Home visit" word, so its symbol (the chip's own,
                    // `StatusPalette.place`) stands after the time; the VoiceOver label says the word.
                    if appointment.isHomeVisit { homeVisitSymbol(style) }
                    // "Remember" follows the time where the word fits whole; a narrow column (visits side by side)
                    // shows its symbol; VoiceOver reads the note with the visit either way.
                    if reminder != nil {
                        ViewThatFits(in: .horizontal) {
                            RememberChip()
                            RememberChip(isCompact: true)
                            Color.clear.frame(width: 0, height: 0)
                        }
                    }
                }
                // The amber badge sits in the top corner: the mark keeps clear of it.
                .padding(.trailing, reminder != nil && CalendarVisitText.attention(of: appointment) != nil ? 20 : 0)
                Text(verbatim: clientName).font(Typography.bodyStrong).foregroundStyle(style.foreground)
                Text(verbatim: appointment.serviceName).font(Typography.meta).foregroundStyle(style.foreground)
            }
            .lineLimit(1)
        case .compact:
            VStack(alignment: .leading, spacing: 0) {
                if showsSymbol { statusSymbol(style) }
                // One line: a name wrapped in a narrow block broke mid-word.
                Text(verbatim: WeekBlockGeometry.shortName(clientName, width: compactWidth))
                    .font(Typography.caption).foregroundStyle(style.foreground)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
        }
    }

    private func homeVisitSymbol(_ style: StatusStyle) -> some View {
        Image(icon: StatusPalette.place.symbol)
            .font(Typography.caption)
            .foregroundStyle(style.foreground)
            .accessibilityHidden(true)
            .accessibilityIdentifier("calendar.visit.homeVisit")
    }

    private func statusSymbol(_ style: StatusStyle) -> some View {
        Image(icon: style.symbol)
            .font(Typography.caption)
            .foregroundStyle(style.foreground)
            .accessibilityHidden(true)
    }
}
