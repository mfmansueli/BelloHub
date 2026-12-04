//
//  DayAgendaList.swift
//  BelloHub
//

import SwiftUI

/// The day as one line in time order (D166): the visits, her breaks, the time she blocked and her free stretches
/// (each a button that books its first time, as the free blocks of the timeline do). It replaces the timeline at the
/// accessibility text sizes, where two visits side by side or an hour of 60 minutes cannot hold readable text.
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
        let items = items
        VStack(alignment: .leading, spacing: 0) {
            ForEach(items) { item in
                let isLast = item.id == items.last?.id
                switch item {
                case .visit(let appointment):
                    VisitListRow(
                        appointment: appointment, clientName: clientName(appointment), text: text,
                        reminder: reminder(appointment), isLast: isLast,
                        onReschedule: { onReschedule(appointment.id) }, onCancel: { onCancel(appointment.id) }
                    )
                    .motionRow()
                case .band(let band):
                    bandRow(band, isLast: isLast).motionRow()
                case .free(let window, let index):
                    freeRow(window, index: index, isLast: isLast).motionRow()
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

    /// A free stretch: its hours and "Free" in the look of what adds something, booking its first time.
    private func freeRow(_ window: FreeWindow, index: Int, isLast: Bool) -> some View {
        let span = span(window.interval)
        let free = String(localized: LocalizedStringResource(
            "calendar.free.title", defaultValue: "Free", locale: formatters.locale
        ))
        return Button { onBook(window.firstStart) } label: {
            AgendaMoment(
                start: window.interval.start, span: span, dot: .hollow, isLast: isLast, formatters: formatters
            ) {
                AddRowLabel(title: "calendar.free.title")
            }
        }
        .buttonStyle(.belloRow)
        .accessibilityLabel(Text(verbatim: SpokenLabel.join([free, span], locale: formatters.locale)))
        .accessibilityHint(Text(verbatim: text.addLabel(at: window.firstStart)))
        .rotorStop(CalendarRotorEntries.freeID(index))
        .accessibilityIdentifier("calendar.free.\(index)")
    }

    @ViewBuilder
    private func bandRow(_ band: CalendarDayLayout.Band, isLast: Bool) -> some View {
        let span = span(band.interval)
        switch band.kind {
        case .breakTime(let label):
            quietRow(band, span: span, isLast: isLast, title: Text(verbatim: label))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(verbatim: SpokenLabel.join([label, span], locale: formatters.locale)))
        case .blocked(let id):
            let reason = blocks.first { $0.id == id }?.reason
            let blocked = String(localized: LocalizedStringResource(
                "availability.dayOff.kind.blocked", defaultValue: "Blocked", locale: formatters.locale
            ))
            Button { onEditBlock(id) } label: {
                quietRow(
                    band, span: span, isLast: isLast, title: Text("availability.dayOff.kind.blocked"), note: reason
                )
            }
            .buttonStyle(.belloRow)
            .accessibilityLabel(Text(verbatim: SpokenLabel.join([blocked, span, reason], locale: formatters.locale)))
            .accessibilityIdentifier("calendar.block.\(id.uuidString)")
        }
    }

    private func quietRow(
        _ band: CalendarDayLayout.Band, span: String, isLast: Bool, title: Text, note: String? = nil
    ) -> some View {
        AgendaMoment(
            start: band.interval.start, span: span, dot: .quiet, isLast: isLast, formatters: formatters
        ) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                title.font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                if let note { Text(verbatim: note).font(Typography.meta).foregroundStyle(Palette.ink2) }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func span(_ interval: DateInterval) -> String {
        (interval.start..<interval.end).formatted(
            Date.IntervalFormatStyle(
                locale: formatters.locale, calendar: formatters.calendar, timeZone: formatters.timeZone
            ).hour().minute()
        )
    }
}
