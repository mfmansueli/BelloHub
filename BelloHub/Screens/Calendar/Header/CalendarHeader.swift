//
//  CalendarHeader.swift
//  BelloHub
//

import SwiftUI

/// The top of the Calendar tab under the title: the month (a tap opens the month calendar), Day or Week (the native
/// segmented control), and in the day mode the week strip (swipe it for another week; dots for how full each day is)
/// and the line that says the day ("4 clients today · free 16:00–18:00", `DayBrief`). It never moves while the day
/// pages under it (D118). At the accessibility sizes it sits at the top of each day's page instead, so the schedule is
/// not squeezed under it. The month is here and not in the navigation bar's large subtitle: with a subtitle, the
/// iPhone SE's bar pushed the large title up into the status bar.
struct CalendarHeader: View {
    @Binding var mode: CalendarViewModel.Mode
    /// The day it describes: the selected one, or the page's own day at the accessibility sizes.
    let day: Date
    let viewModel: CalendarViewModel
    let now: Date
    let formatters: Formatters
    /// A day chosen on the strip (a jump: the content crossfades).
    let onSelectDay: (Date) -> Void
    /// A swipe of the strip, by whole weeks.
    let onShiftWeek: (Int) -> Void
    /// A day chosen on the month calendar (a jump).
    let onChooseDay: (Date) -> Void
    /// VoiceOver's previous and next on the month: a day, or a week in the week mode.
    let onStep: (Int) -> Void
    /// False when the header sits inside a page (the accessibility sizes): the page swipes, the strip does not.
    var stripSwipes = true
    var term: ClientTerm = .client

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            CalendarMonthButton(day: day, mode: mode, formatters: formatters, onChoose: onChooseDay, onStep: onStep)
                .padding(.horizontal, Spacing.gutter)
                // Its 44 pt target reaches up under the large title, where the line reads as the title's subtitle.
                // At the accessibility sizes the title is inline and the header opens the page: no reach, or the
                // month slid under the bar.
                .padding(.top, typeSize.isAccessibilitySize ? 0 : -Spacing.md)
                .padding(.bottom, typeSize.isAccessibilitySize ? 0 : -Spacing.sm)
            SegmentedChoiceRow(
                title: "calendar.mode.label", selection: $mode, options: CalendarViewModel.Mode.allCases,
                label: { modeTitle($0) }, identifier: "calendar.modePicker", titleStyle: .menuOnly
            )
            .padding(.horizontal, Spacing.gutter)
            if mode == .day {
                CalendarWeekStrip(
                    day: day, viewModel: viewModel, now: now, formatters: formatters,
                    onSelectDay: onSelectDay, onShiftWeek: onShiftWeek, swipes: stripSwipes, term: term
                )
                Group {
                    if viewModel.isLoaded(day) {
                        CalendarDayLine(
                            brief: viewModel.brief(for: day, now: now),
                            text: DayBriefText(formatters: formatters, term: term)
                        )
                    } else {
                        // Keeps the line's height while the visits load, so the pages under it do not jump.
                        Text(verbatim: " ").font(Typography.meta).hidden()
                    }
                }
                .padding(.horizontal, Spacing.gutter)
            }
        }
        .padding(.bottom, Spacing.sm)
    }

    private func modeTitle(_ mode: CalendarViewModel.Mode) -> String {
        let key: LocalizedStringResource = switch mode {
        case .day: "calendar.mode.day"
        case .week: "calendar.mode.week"
        }
        return key.resolved(in: locale)
    }
}
