//
//  HomeTodayRow.swift
//  BelloHub
//

import SwiftUI

/// One visit of the rest of today (D162): its time at the start, the dot of the agenda on the line, the client, the
/// service, and a chip only when something is not normal (not confirmed, at the client's). The whole row opens the
/// visit.
struct HomeTodayRow: View {
    let visit: AgendaDigest.Visit
    let formatters: Formatters
    let isLast: Bool
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var appointment: Appointment { visit.appointment }
    private var showsStatus: Bool { HomeVisitChips.showsStatus(appointment.status) }

    var body: some View {
        let time = formatters.time(appointment.startsAt)
        let parts = formatters.timeParts(appointment.startsAt)
        NavigationLink(value: AgendaRoute.appointment(id: appointment.id)) {
            TimelineRow(
                day: parts.clock, month: parts.period, date: time,
                dot: appointment.status.holdsTime ? .area(.agenda) : .quiet, isLast: isLast, isTime: true
            ) {
                words.overlay(alignment: .bottom) {
                    // One column at the accessibility sizes: `TimelineRow` draws its own.
                    if !isLast, !dynamicTypeSize.isAccessibilitySize {
                        Rectangle().fill(Palette.hairline).frame(height: 1).offset(y: Spacing.md)
                    }
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        // The line hides its time from VoiceOver: here the time comes first.
        .accessibilityElement(children: .combine)
        .accessibilityLabel { label in
            Text(verbatim: time)
            label
        }
        .accessibilityIdentifier("home.visit.\(appointment.id.uuidString)")
        .rotorStop(HomeRotorEntries.stopID(appointment.id))
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(verbatim: visit.clientName)
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
            Text(
                verbatim: "\(appointment.serviceName) · \(formatters.minutes(appointment.totalMinutes))",
                spokenAs: [appointment.serviceName, formatters.spokenDuration(minutes: appointment.totalMinutes)],
                locale: locale
            )
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
            // A first visit is news, not a problem: quiet words (D160).
            if visit.isFirst {
                Text("clients.badge.new").font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            if showsStatus || appointment.isHomeVisit {
                FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.xs, wrapsLongChildren: true) {
                    if showsStatus { AppointmentStatusChip(status: appointment.status) }
                    if appointment.isHomeVisit { HomeVisitChip() }
                }
                .padding(.top, Spacing.xxs)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
