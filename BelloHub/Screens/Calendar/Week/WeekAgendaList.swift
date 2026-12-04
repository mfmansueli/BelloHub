//
//  WeekAgendaList.swift
//  BelloHub
//

import SwiftUI

/// The week as a list of days with their visits. It replaces the grid at accessibility text sizes, where seven
/// columns cannot hold readable text: the same visits, at the size the person chose, with 44 pt rows. Each visit is
/// a `VisitListRow`, so a long press offers Reschedule and Cancel here too, as on the grid it replaces.
struct WeekAgendaList: View {
    let days: [Date]
    let visits: (Date) -> [Appointment]
    let clientName: (Appointment) -> String
    let now: Date
    let formatters: Formatters
    let onSelectDay: (Date) -> Void
    let onAdd: (Date) -> Void
    let onReschedule: (UUID) -> Void
    let onCancel: (UUID) -> Void

    @Namespace private var rotorSpace

    private var text: CalendarVisitText { CalendarVisitText(formatters: formatters) }

    // Not lazy: seven sections, and the "Visits" rotor can only reach rows that exist.
    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            ForEach(days, id: \.self) { day in section(day) }
        }
        .motionRows(ids: days.flatMap { visits($0).map(\.id) }, context: days.first ?? Date.distantPast)
        .padding(.horizontal, Spacing.gutter)
        .rotors([
            ScreenRotor(
                title: LocalizedStringResource("rotor.visits", defaultValue: "Appointments"),
                entries: CalendarRotorEntries.visits(
                    days.flatMap(visits), clientName: clientName, formatters: formatters, withDay: true
                )
            )
        ], in: rotorSpace, locale: formatters.locale)
    }

    private func section(_ day: Date) -> some View {
        let dayVisits = visits(day)
        return VStack(alignment: .leading, spacing: 0) {
            Button { onSelectDay(day) } label: {
                SectionHeader(title: Text(verbatim: formatters.weekdayDayMonth(day)), placement: .inline)
                    .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            }
            .accessibilityAddTraits(.isHeader)
            .accessibilityHint(Text("calendar.week.dayHint"))
            .accessibilityIdentifier("calendar.agenda.day.\(formatters.calendar.component(.day, from: day))")
            if dayVisits.isEmpty {
                Text("calendar.agenda.noVisits").font(Typography.meta).foregroundStyle(Palette.ink2)
                    .padding(.vertical, Spacing.xs)
            }
            ForEach(dayVisits) { visit in
                VisitListRow(
                    appointment: visit, clientName: clientName(visit), text: text,
                    isLast: visit.id == dayVisits.last?.id,
                    onReschedule: { onReschedule(visit.id) }, onCancel: { onCancel(visit.id) }
                )
                .motionRow()
            }
            Button { onAdd(day) } label: { AddRowLabel(title: "calendar.agenda.add") }
                .accessibilityIdentifier("calendar.agenda.add.\(formatters.calendar.component(.day, from: day))")
        }
    }
}
