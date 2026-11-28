//
//  CalendarHeader.swift
//  BelloHub
//

import SwiftUI

/// The top of the Calendar tab: the date (a native compact date picker, which is also the way to jump to any day),
/// previous and next, "Today", the Day/Week control and, in the day mode, the week strip.
struct CalendarHeader: View {
    @Binding var mode: CalendarViewModel.Mode
    let selectedDay: Date
    let weekDays: [Date]
    let now: Date
    let formatters: Formatters
    let onSelectDay: (Date) -> Void
    let onStep: (Bool) -> Void
    let onToday: () -> Void

    @Namespace private var selection
    @Environment(\.motionPolicy) private var policy
    @Environment(\.locale) private var locale

    private var isOnToday: Bool {
        formatters.calendar.isDate(selectedDay, inSameDayAs: now)
            && (mode == .day || weekDays.contains { formatters.calendar.isDate($0, inSameDayAs: now) })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            dateRow
            SegmentedChoiceRow(
                title: "calendar.mode.label", selection: $mode, options: CalendarViewModel.Mode.allCases,
                label: { modeTitle($0) }, identifier: "calendar.modePicker", titleStyle: .menuOnly
            )
            if mode == .day { weekStrip }
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.bottom, Spacing.sm)
    }

    // MARK: - Parts

    private func modeTitle(_ mode: CalendarViewModel.Mode) -> String {
        let key: LocalizedStringResource = switch mode {
        case .day: "calendar.mode.day"
        case .week: "calendar.mode.week"
        }
        return key.resolved(in: locale)
    }

    /// The date with its buttons in one row, or the buttons under the date when the row does not fit. At the
    /// accessibility sizes the compact date picker alone is almost as wide as the screen ("Nov 26, 2026" is about
    /// 335 pt at AX5), and one row with previous and next made the whole tab about 90 pt wider than the iPhone: every
    /// line of the calendar lost its first letters and Next sat half off the screen (w4-calfix).
    private var dateRow: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Spacing.sm) {
                datePicker
                Spacer(minLength: Spacing.sm)
                stepButtons
            }
            VStack(alignment: .leading, spacing: Spacing.sm) {
                datePicker
                HStack(spacing: Spacing.sm) { stepButtons }
            }
        }
    }

    private var datePicker: some View {
        DatePicker(
            selection: Binding(get: { selectedDay }, set: { onSelectDay($0) }), displayedComponents: .date
        ) { Text("calendar.date.label") }
        .labelsHidden()
        .environment(\.timeZone, formatters.timeZone)
        .environment(\.calendar, formatters.calendar)
        .frame(minHeight: Spacing.touchTarget)
        .accessibilityIdentifier("calendar.datePicker")
    }

    @ViewBuilder
    private var stepButtons: some View {
        if !isOnToday {
            Button(action: onToday) { Text("calendar.today") }
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("calendar.todayButton")
        }
        stepButton(forward: false)
        stepButton(forward: true)
    }

    private func stepButton(forward: Bool) -> some View {
        Button { onStep(forward) } label: {
            Image(icon: forward ? .forward : .back)
                .iconFont(15, weight: .semibold).foregroundStyle(Palette.ink)
                .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
                .background(Palette.sunken, in: Circle())
        }
        .accessibilityLabel(stepLabel(forward: forward))
        // The arrow stops growing at AX3 (`IconMetrics`): a long press shows it with its name in the large HUD.
        .accessibilityShowsLargeContentViewer()
        .accessibilityIdentifier(forward ? "calendar.nextButton" : "calendar.previousButton")
    }

    private func stepLabel(forward: Bool) -> Text {
        switch (mode, forward) {
        case (.day, false): Text("calendar.nav.previousDay")
        case (.day, true): Text("calendar.nav.nextDay")
        case (.week, false): Text("calendar.nav.previousWeek")
        case (.week, true): Text("calendar.nav.nextWeek")
        }
    }

    private var weekStrip: some View {
        HStack(spacing: 0) {
            ForEach(weekDays, id: \.self) { day in
                let isSelected = formatters.calendar.isDate(day, inSameDayAs: selectedDay)
                let isToday = formatters.calendar.isDate(day, inSameDayAs: now)
                Button { onSelectDay(day) } label: {
                    VStack(spacing: Spacing.xs) {
                        Text(verbatim: weekdayShort(day)).font(Typography.footnote).foregroundStyle(Palette.ink2)
                        Text(verbatim: formatters.number(formatters.calendar.component(.day, from: day)))
                            .font(Typography.bodyStrong)
                            .foregroundStyle(numberColor(isSelected: isSelected, isToday: isToday))
                            .frame(minWidth: 36, minHeight: 36)
                            // One indicator that slides from the old day to the new one (matched geometry), instead
                            // of a fill that switches off in one place and on in another.
                            .background {
                                if isSelected {
                                    Circle().fill(Palette.selectionFill)
                                        .matchedGeometryEffect(id: "fill", in: selection)
                                }
                            }
                            // The ring carries the state: the selection fill alone is 1.4:1 on the page in light.
                            .overlay {
                                if isSelected {
                                    Circle().strokeBorder(Palette.selectionInk, lineWidth: 1.5)
                                        .matchedGeometryEffect(id: "ring", in: selection)
                                }
                            }
                    }
                    .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(verbatim: formatters.weekdayDayMonth(day)))
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityIdentifier("calendar.stripDay.\(formatters.calendar.component(.day, from: day))")
            }
        }
        .animation(MotionChange.animation(.settle, policy: policy), value: selectedDay)
    }

    private func numberColor(isSelected: Bool, isToday: Bool) -> Color {
        if isSelected { return Palette.selectionInk }
        return isToday ? Palette.roseText : Palette.ink
    }

    private func weekdayShort(_ day: Date) -> String {
        day.formatted(Date.FormatStyle(locale: formatters.locale, calendar: formatters.calendar,
                                       timeZone: formatters.timeZone).weekday(.abbreviated))
    }
}
