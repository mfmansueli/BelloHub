//
//  CalendarWeekPage.swift
//  BelloHub
//

import SwiftUI

/// One week of the Calendar tab's pager: the grid of seven columns (a list at the accessibility sizes), a day heading
/// opening that day, and the way back to the day view. Swiping moves a whole week.
struct CalendarWeekPage<Top: View>: View {
    let weekStart: Date
    let viewModel: CalendarViewModel
    let now: Date
    let formatters: Formatters
    let term: ClientTerm
    let hourHeight: CGFloat
    let actions: CalendarActions
    let top: Top

    @Environment(\.dynamicTypeSize) private var typeSize

    private var weekDays: [Date] { viewModel.days.week(containing: weekStart) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                top
                content.padding(.top, Spacing.sm)
            }
            .padding(.bottom, Spacing.lg)
        }
        .accessibilityIdentifier("calendar.weekPage.\(formatters.calendar.component(.day, from: weekStart))")
    }

    @ViewBuilder
    private var content: some View {
        if !viewModel.isLoaded(weekStart) {
            CalendarSkeleton()
        } else if typeSize.isAccessibilitySize {
            WeekAgendaList(
                days: weekDays, visits: viewModel.visits(on:), clientName: viewModel.clientName(of:), now: now,
                formatters: formatters, onSelectDay: actions.openDay,
                onAdd: { actions.book(viewModel.bookingStart(on: $0)) }, onReschedule: actions.reschedule,
                onCancel: actions.cancel
            )
        } else {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                if viewModel.weekIsEmpty(weekStart) {
                    Text("calendar.week.empty")
                        .font(Typography.meta).foregroundStyle(Palette.ink2)
                        .padding(.horizontal, Spacing.gutter)
                        .accessibilityIdentifier("calendar.week.empty")
                }
                WeekGridView(
                    layouts: weekDays.map(viewModel.layout(for:)), appointments: viewModel.appointments,
                    clientName: viewModel.clientName(of:), now: now, formatters: formatters, hourHeight: hourHeight,
                    headingLabel: { day in
                        DayBriefText(formatters: formatters, term: term)
                            .heading(day, brief: viewModel.brief(for: day, now: now))
                    },
                    onSelectDay: actions.openDay, onTapSlot: { actions.book($0) }, onReschedule: actions.reschedule,
                    onCancel: actions.cancel, onEditBlock: actions.editBlock
                )
                Button(action: actions.showDayView) { Text("calendar.week.useDayView") }
                    .buttonStyle(.belloLink)
                    .padding(.horizontal, Spacing.gutter)
                    .accessibilityIdentifier("calendar.week.dayViewButton")
            }
        }
    }
}
