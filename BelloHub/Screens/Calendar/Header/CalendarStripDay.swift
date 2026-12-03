//
//  CalendarStripDay.swift
//  BelloHub
//

import SwiftUI

/// One day of the week strip: the weekday, the date in a ring when it is the one shown, and up to three dots for how
/// full the day is (`DayOccupancy`), never one per client. A day she does not work has its date in `ink2` and no
/// dots; the dots of a day that is over are muted. The selection fill slides from day to day (one indicator), with the
/// ring carrying the state, because the fill alone is 1.4:1 on the page in light. Seven days share the width, so the
/// day stops growing at the first accessibility size (past it the weekdays and dates broke a letter per line on the
/// iPhone SE) and a long press shows it large, as the tab bar does; VoiceOver reads the whole date.
struct CalendarStripDay: View {
    let day: Date
    let isSelected: Bool
    let isToday: Bool
    let isPast: Bool
    let works: Bool
    let reading: DayOccupancy.Reading?
    /// What VoiceOver reads after the date ("24 clients, almost full"); nil while the week loads.
    let value: String?
    let formatters: Formatters
    /// The strip's namespace, so the selection slides between days.
    let selection: Namespace.ID
    let onSelect: () -> Void

    /// The dot's size and the room the row keeps for the dots on every day, so the dates line up.
    private static let dot: CGFloat = 5

    private var dots: Int {
        works ? (reading?.level.dots ?? 0) : 0
    }

    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: Spacing.xs) {
                Text(verbatim: weekdayShort).font(Typography.footnote).foregroundStyle(Palette.ink2)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    // Arabic weekdays shrunk to fill the column ran into each other: a hair of space each side.
                    .padding(.horizontal, Spacing.xxs)
                Text(verbatim: number)
                    .font(Typography.bodyStrong)
                    .foregroundStyle(numberColor)
                    .lineLimit(1).minimumScaleFactor(0.7)
                    .frame(minWidth: 36, minHeight: 36)
                    .background {
                        if isSelected {
                            Circle().fill(Palette.selectionFill).matchedGeometryEffect(id: "fill", in: selection)
                        }
                    }
                    .overlay {
                        if isSelected {
                            Circle().strokeBorder(Palette.selectionInk, lineWidth: 1.5)
                                .matchedGeometryEffect(id: "ring", in: selection)
                        }
                    }
                HStack(spacing: 3) {
                    ForEach(0..<max(dots, 0), id: \.self) { _ in
                        Circle().fill(isPast ? Palette.ink3 : Palette.accent)
                            .frame(width: Self.dot, height: Self.dot)
                    }
                }
                .frame(height: Self.dot)
                .accessibilityHidden(true)
            }
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget)
            .contentShape(Rectangle())
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .buttonStyle(.belloRow)
        .accessibilityShowsLargeContentViewer {
            Text(verbatim: "\(weekdayShort) \(number)")
        }
        .accessibilityLabel(Text(verbatim: label))
        .accessibilityValue(Text(verbatim: value ?? ""))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("calendar.stripDay.\(formatters.calendar.component(.day, from: day))")
    }

    /// "Today, Thursday, November 26" for today, otherwise the date alone.
    private var label: String {
        let date = formatters.weekdayDayMonth(day)
        guard isToday else { return date }
        let today = String(localized: LocalizedStringResource("calendar.today", locale: formatters.locale))
        return SpokenLabel.join([today, date], locale: formatters.locale)
    }

    private var number: String {
        formatters.number(formatters.calendar.component(.day, from: day))
    }

    private var numberColor: Color {
        if isSelected { return Palette.selectionInk }
        if isToday { return Palette.roseText }
        return works ? Palette.ink : Palette.ink2
    }

    private var weekdayShort: String {
        day.formatted(Date.FormatStyle(locale: formatters.locale, calendar: formatters.calendar,
                                       timeZone: formatters.timeZone).weekday(.abbreviated))
    }
}
