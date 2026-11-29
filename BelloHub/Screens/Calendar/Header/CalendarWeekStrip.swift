//
//  CalendarWeekStrip.swift
//  BelloHub
//

import SwiftUI

/// The seven days of the week as a row that pages by week: swipe it for the week before or after (the same weekday is
/// shown, as in the iPhone's Calendar), tap a day to show it. When the day pages into another week, the strip glides
/// to that week; a day chosen far away is simply there. VoiceOver reads each day with how full it is and offers the
/// previous and next day and week as actions, since there are no arrow buttons.
struct CalendarWeekStrip: View {
    let day: Date
    let viewModel: CalendarViewModel
    let now: Date
    let formatters: Formatters
    let onSelectDay: (Date) -> Void
    let onShiftWeek: (Int) -> Void
    /// False at the accessibility sizes, where the strip sits inside a day's page that already swipes: one swipe on
    /// one thing. The strip then shows the page's week only.
    var swipes = true
    var term: ClientTerm = .client

    @State private var week: Date?
    @Namespace private var selection
    @Environment(\.motionPolicy) private var policy

    private var days: CalendarDays { viewModel.days }
    private var shownWeek: Date { CalendarPaging.page(of: day, mode: .week, days: days) }

    var body: some View {
        if swipes { pager } else { weekRow(shownWeek) }
    }

    private var pager: some View {
        PagedScroller(
            pages: CalendarPaging.weeks(around: viewModel.pageAnchor, days: days), position: $week, fillsHeight: false,
            onSettle: settle
        ) { weekStart in
            weekRow(weekStart)
        }
        // New pages around a new anchor: a new strip, on the shown week.
        .id(viewModel.pageAnchor)
        .onAppear { week = shownWeek }
        .onChange(of: shownWeek) { _, target in follow(target) }
    }

    /// A swipe of the strip came to rest on another week: the same weekday there is shown.
    private func settle(_ swiped: Date) {
        guard swiped != shownWeek else { return }
        let weeks = (days.calendar.dateComponents([.day], from: shownWeek, to: swiped).day ?? 0) / 7
        if weeks != 0 { onShiftWeek(weeks) }
    }

    /// The strip follows the day: a glide to the next or previous week, otherwise straight there.
    private func follow(_ target: Date) {
        guard week != target else { return }
        switch CalendarPaging.change(from: week ?? target, to: target, mode: .week, days: days) {
        case .page:
            withAnimation(MotionChange.animation(.settle, policy: policy)) { week = target }
        case .jump, .none:
            week = target
        }
    }

    private func weekRow(_ weekStart: Date) -> some View {
        let weekDays = days.week(containing: weekStart)
        let readings = viewModel.isLoaded(weekOf: weekStart) ? viewModel.occupancy(weekOf: weekStart, now: now) : [:]
        return HStack(spacing: 0) {
            ForEach(weekDays, id: \.self) { stripDay in
                CalendarStripDay(
                    day: stripDay, isSelected: days.isSameDay(stripDay, day), isToday: days.isSameDay(stripDay, now),
                    isPast: days.interval(of: stripDay).end <= now, works: viewModel.works(on: stripDay),
                    reading: readings[stripDay],
                    value: viewModel.isLoaded(stripDay) ? DayBriefText(formatters: formatters, term: term).occupancy(
                        viewModel.brief(for: stripDay, now: now), reading: readings[stripDay]
                    ) : nil,
                    formatters: formatters, selection: selection, onSelect: { onSelectDay(stripDay) }
                )
                .accessibilityAction(named: Text("calendar.nav.previousDay")) { onSelectDay(step(-1)) }
                .accessibilityAction(named: Text("calendar.nav.nextDay")) { onSelectDay(step(1)) }
                .accessibilityAction(named: Text("calendar.nav.previousWeek")) { onShiftWeek(-1) }
                .accessibilityAction(named: Text("calendar.nav.nextWeek")) { onShiftWeek(1) }
            }
        }
        .padding(.horizontal, Spacing.gutter)
        // One indicator that slides from the old day to the new one (matched geometry), instead of a fill that switches
        // off in one place and on in another.
        .animation(MotionChange.animation(.settle, policy: policy), value: day)
    }

    private func step(_ days: Int) -> Date {
        CalendarPaging.step(day, by: days, mode: .day, days: self.days)
    }
}
