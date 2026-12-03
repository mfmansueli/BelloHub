//
//  DayAgendaList.swift
//  BelloHub
//

import SwiftUI

/// The day as a list in time order: the visits, her breaks, the time she blocked and her free stretches (dashed, each a
/// button that books its first time, as the free blocks of the timeline do). It replaces the timeline at accessibility
/// text sizes, where two visits side by side or an hour of 60 minutes cannot hold readable text.
struct DayAgendaList: View {
    let layout: CalendarDayLayout
    let appointments: [Appointment]
    let blocks: [TimeBlock]
    /// The free stretches from now on (`FreeWindows`).
    let freeWindows: [FreeWindow]
    let clientName: (Appointment) -> String
    let reminder: (Appointment) -> String?
    let formatters: Formatters
    let onBook: (Date) -> Void
    let onReschedule: (UUID) -> Void
    let onCancel: (UUID) -> Void
    let onEditBlock: (UUID) -> Void

    /// What the list shows, merged and sorted by start.
    private enum Item: Identifiable {
        case visit(Appointment)
        case band(CalendarDayLayout.Band)
        case free(FreeWindow, index: Int)

        var id: String {
            switch self {
            case .visit(let appointment): appointment.id.uuidString
            case .band(let band): band.id
            case .free(let window, _): "free-\(window.interval.start.timeIntervalSince1970)"
            }
        }

        var start: Date {
            switch self {
            case .visit(let appointment): appointment.startsAt
            case .band(let band): band.interval.start
            case .free(let window, _): window.interval.start
            }
        }
    }

    @Namespace private var rotorSpace

    private var text: CalendarVisitText { CalendarVisitText(formatters: formatters) }

    private var items: [Item] {
        let free = freeWindows.enumerated().map { Item.free($0.element, index: $0.offset) }
        return (appointments.map(Item.visit) + layout.bands.map(Item.band) + free).sorted { $0.start < $1.start }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ForEach(items) { item in
                switch item {
                case .visit(let appointment):
                    VisitListRow(
                        appointment: appointment, clientName: clientName(appointment), text: text,
                        reminder: reminder(appointment),
                        onReschedule: { onReschedule(appointment.id) }, onCancel: { onCancel(appointment.id) }
                    )
                    .motionRow()
                case .band(let band):
                    bandRow(band).motionRow()
                case .free(let window, let index):
                    freeRow(window, index: index).motionRow()
                }
            }
        }
        .motionRows(ids: items.map(\.id), context: layout.day)
        .padding(.horizontal, Spacing.gutter)
        .rotors([
            ScreenRotor(
                title: LocalizedStringResource("rotor.visits", defaultValue: "Appointments"),
                entries: CalendarRotorEntries.visits(
                    appointments, clientName: clientName, formatters: formatters, withDay: false
                )
            ),
            ScreenRotor(
                title: LocalizedStringResource("rotor.freeTimes", defaultValue: "Free slots"),
                entries: CalendarRotorEntries.freeTimes(freeWindows, formatters: formatters)
            )
        ], in: rotorSpace, locale: formatters.locale)
    }

    /// A free stretch: "Free · 16:00–18:00" in a dashed outline, booking its first time.
    private func freeRow(_ window: FreeWindow, index: Int) -> some View {
        Button { onBook(window.firstStart) } label: {
            FreeTimeBlock(window: window, isWholeDay: false, formatters: formatters)
                .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        }
        .buttonStyle(.belloRow)
        .rotorStop(CalendarRotorEntries.freeID(index))
        .accessibilityIdentifier("calendar.free.\(index)")
    }

    @ViewBuilder
    private func bandRow(_ band: CalendarDayLayout.Band) -> some View {
        let span = (band.interval.start..<band.interval.end).formatted(
            Date.IntervalFormatStyle(locale: formatters.locale, calendar: formatters.calendar,
                                     timeZone: formatters.timeZone).hour().minute()
        )
        switch band.kind {
        case .breakTime(let label):
            row(
                Text(spoken: "\(label) · \(span)", locale: formatters.locale), fill: Palette.sunken,
                foreground: Palette.ink2
            )
        case .blocked(let id):
            let reason = blocks.first { $0.id == id }?.reason
            let base = String(localized: LocalizedStringResource(
                "calendar.band.blocked", defaultValue: "Blocked · \(span)", locale: formatters.locale
            ))
            Button { onEditBlock(id) } label: {
                row(Text(spoken: reason.map { "\(base) · \($0)" } ?? base, locale: formatters.locale),
                    fill: Palette.neutralWash, foreground: Palette.neutralText)
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("calendar.block.\(id.uuidString)")
        }
    }

    private func row(_ label: Text, fill: Color, foreground: Color) -> some View {
        label.font(Typography.meta).foregroundStyle(foreground)
            .multilineTextAlignment(.leading)
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .background(fill, in: RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
    }
}
