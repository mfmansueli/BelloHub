//
//  CalendarMonthButton.swift
//  BelloHub
//

import SwiftUI

/// The month and year under the large "Calendar" title (the navigation bar's own subtitle place, iOS 26), in the accent
/// colour: a tap opens the system's month calendar (the graphical date picker) in a popover anchored to it, the same
/// calendar the compact date picker opens, so any day is two taps away. The date row with its pill and arrows is gone
/// (D118): swiping the day, the week strip and Today cover the rest.
struct CalendarMonthButton: View {
    let day: Date
    let mode: CalendarViewModel.Mode
    let formatters: Formatters
    let onChoose: (Date) -> Void
    /// VoiceOver's previous and next (a day or a week, as the mode pages): the swipe has no button to find.
    let onStep: (Int) -> Void

    @State private var isPicking = false

    private var title: String {
        day.formatted(Date.FormatStyle(locale: formatters.locale, calendar: formatters.calendar,
                                       timeZone: formatters.timeZone).month(.wide).year())
    }

    var body: some View {
        Button { isPicking = true } label: {
            Text(verbatim: title)
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.accent)
                .frame(minHeight: Spacing.touchTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(Text("calendar.month.hint"))
        .accessibilityAction(named: Text(mode == .day ? "calendar.nav.previousDay" : "calendar.nav.previousWeek")) {
            onStep(-1)
        }
        .accessibilityAction(named: Text(mode == .day ? "calendar.nav.nextDay" : "calendar.nav.nextWeek")) {
            onStep(1)
        }
        .accessibilityIdentifier("calendar.monthButton")
        .popover(isPresented: $isPicking) {
            DatePicker(
                selection: Binding(get: { day }, set: { chosen in
                    isPicking = false
                    onChoose(chosen)
                }),
                displayedComponents: .date
            ) { Text("calendar.date.label") }
            .datePickerStyle(.graphical)
            .labelsHidden()
            .environment(\.timeZone, formatters.timeZone)
            .environment(\.calendar, formatters.calendar)
            .tint(Palette.accent)
            .frame(minWidth: 320)
            .padding(Spacing.sm)
            .presentationCompactAdaptation(.popover)
            // A solid card: through the popover's clear glass the strip's weekdays ran into the month's own.
            .presentationBackground(Palette.surface)
            .accessibilityIdentifier("calendar.datePicker")
        }
    }
}
