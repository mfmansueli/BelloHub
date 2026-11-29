//
//  CalendarDayPage.swift
//  BelloHub
//

import SwiftUI

/// One day of the Calendar tab's pager, scrolling on its own: the day's timeline (or its list at the accessibility
/// sizes) with its free time as dashed blocks; on a working day with nothing booked, the card that sends her link
/// above it; on a day off, the day-off view instead of an empty grid (D118). It opens where she needs it
/// (`CalendarDayLayout.opening`).
struct CalendarDayPage<Top: View>: View {
    let day: Date
    let viewModel: CalendarViewModel
    let now: Date
    let formatters: Formatters
    let hourHeight: CGFloat
    let actions: CalendarActions
    /// What sits above the day inside its scroll (the header, at the accessibility sizes).
    let top: Top

    @Environment(\.dynamicTypeSize) private var typeSize

    /// The top of the scrolled content, where an empty or closed day opens.
    private static var topID: String { "calendar.top" }

    var body: some View {
        if isDayOffAlone {
            // A day off with nothing booked is the whole page: its state sits in the middle, under the header.
            CenteredScreen(spacing: Spacing.sm, margin: 0) {
                top
                dayOffView(visits: []).padding(.horizontal, Spacing.gutter)
            }
            .accessibilityIdentifier("calendar.page.\(formatters.calendar.component(.day, from: day))")
        } else {
            scrollingPage
        }
    }

    private var isDayOffAlone: Bool {
        viewModel.isLoaded(day) && viewModel.layout(for: day).isClosed && viewModel.visits(on: day).isEmpty
    }

    private var scrollingPage: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    top
                    content.padding(.top, Spacing.sm)
                }
                .id(Self.topID)
                .padding(.bottom, Spacing.lg)
            }
            .onAppear { scroll(proxy) }
            .onChange(of: viewModel.isLoaded(day)) { scroll(proxy) }
        }
        .accessibilityIdentifier("calendar.page.\(formatters.calendar.component(.day, from: day))")
    }

    @ViewBuilder
    private var content: some View {
        if !viewModel.isLoaded(day) {
            CalendarSkeleton()
        } else {
            let layout = viewModel.layout(for: day)
            let visits = viewModel.visits(on: day)
            if layout.isClosed {
                dayOff(layout, visits: visits)
            } else {
                let windows = viewModel.freeWindows(on: day, now: now)
                VStack(alignment: .leading, spacing: Spacing.md) {
                    // Nothing booked and time still free: her link fills the day (D118).
                    if visits.isEmpty, !windows.isEmpty {
                        CalendarLinkCard(onOpenBookingPage: actions.openBookingPage)
                    }
                    schedule(layout, visits: visits, windows: windows)
                }
            }
        }
    }

    @ViewBuilder
    private func dayOff(_ layout: CalendarDayLayout, visits: [Appointment]) -> some View {
        if visits.isEmpty {
            dayOffView(visits: visits)
        } else {
            // Visits she booked on her day off stay in view, under the card.
            VStack(alignment: .leading, spacing: Spacing.md) {
                dayOffView(visits: visits)
                schedule(layout, visits: visits, windows: [])
            }
        }
    }

    private func dayOffView(visits: [Appointment]) -> CalendarDayOffView {
        let reason: CalendarDayOffView.Reason = viewModel.layout(for: day).dayOff == nil ? .weekday : .closedDate
        return CalendarDayOffView(
            reason: reason, isCompact: !visits.isEmpty,
            onBookAnyway: { actions.book(viewModel.bookingStart(on: day)) }, onChangeHours: actions.openHours
        )
    }

    @ViewBuilder
    private func schedule(_ layout: CalendarDayLayout, visits: [Appointment], windows: [FreeWindow]) -> some View {
        if typeSize.isAccessibilitySize {
            DayAgendaList(
                layout: layout, appointments: visits, blocks: viewModel.blocks, freeWindows: windows,
                clientName: viewModel.clientName(of:), reminder: viewModel.reminder(for:), formatters: formatters,
                onBook: { actions.book($0) }, onReschedule: actions.reschedule, onCancel: actions.cancel,
                onEditBlock: actions.editBlock
            )
        } else {
            DayTimelineView(
                layout: layout, appointments: visits, blocks: viewModel.blocks, freeWindows: windows,
                isWholeDayFree: viewModel.brief(for: day, now: now).free == .allDay,
                clientName: viewModel.clientName(of:), reminder: viewModel.reminder(for:), now: now,
                formatters: formatters, hourHeight: hourHeight, onTapSlot: { actions.book($0) },
                onReschedule: actions.reschedule, onCancel: actions.cancel, onEditBlock: actions.editBlock
            )
        }
    }

    /// Brings the part of the day she needs into view: an empty or closed day at its top, where its next step is; a
    /// day with visits an hour before now today, otherwise at her first visit.
    private func scroll(_ proxy: ScrollViewProxy) {
        guard viewModel.isLoaded(day) else { return }
        let layout = viewModel.layout(for: day)
        switch layout.opening(now: now, isToday: viewModel.isToday(day, now: now)) {
        case .top: proxy.scrollTo(Self.topID, anchor: .top)
        case .hour(let index): proxy.scrollTo(CalendarRotorEntries.hourID(index), anchor: .top)
        }
    }
}
