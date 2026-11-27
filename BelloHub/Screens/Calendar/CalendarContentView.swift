//
//  CalendarContentView.swift
//  BelloHub
//

import SwiftUI

/// The Calendar tab: the header (date, Day/Week, week strip), then the day timeline or the week. The day view is the
/// accessible default; the week grid is the dense exception, and at accessibility text sizes the week becomes a list.
/// The header is pinned except at those sizes, where it scrolls with the content so the schedule is not squeezed.
struct CalendarContentView: View {
    @State private var viewModel: CalendarViewModel
    private let settings: CalendarSettings

    @State private var agendaSheet: AgendaSheet?
    @ScaledMetric(relativeTo: .body) private var dayHourHeight: CGFloat = 64
    @ScaledMetric(relativeTo: .caption) private var weekHourHeight: CGFloat = 36
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.locale) private var locale
    @Environment(\.motionPolicy) private var policy
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @Environment(ToastService.self) private var toasts

    init(viewModel: CalendarViewModel, settings: CalendarSettings) {
        _viewModel = State(initialValue: viewModel)
        self.settings = settings
    }

    private var formatters: Formatters { settings.formatters(locale: locale) }

    private var monthTitle: String {
        let style = Date.FormatStyle(locale: locale, calendar: formatters.calendar, timeZone: formatters.timeZone)
        return viewModel.selectedDay.formatted(style.month(.wide)).capitalized(with: locale)
    }

    private var yearSubtitle: String {
        let style = Date.FormatStyle(locale: locale, calendar: formatters.calendar, timeZone: formatters.timeZone)
        return viewModel.selectedDay.formatted(style.year())
    }

    var body: some View {
        TimelineView(.everyMinute) { context in
            screen(now: context.date)
        }
        .background(Palette.bg)
        // One title pattern on every tab (owner, 2026-11-28): the month of the shown day is the title, as in Apple's
        // Calendar, and the year its subtitle; the tab bar already says "Calendar".
        .navigationTitle(Text(verbatim: monthTitle))
        .navigationSubtitle(Text(verbatim: yearSubtitle))
        .toolbarTitleDisplayMode(.inlineLarge)
        .toolbar { toolbar }
        .agendaSheet(item: $agendaSheet)
        .onChange(of: navigation?.calendarDay, initial: true) { showAskedDay() }
        // No stopListening on disappear (WORK-12): a visit pushed on this stack, a sheet or another tab hides the
        // calendar for a moment, and stopping there emptied the week, so coming back showed the skeleton again. The
        // listeners end with the ViewModel (its TaskBag), which goes with the signed-in session; appearing again only
        // restarts what is not running.
        .task { viewModel.startListening() }
    }

    // MARK: - Screen

    private func screen(now: Date) -> some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if typeSize.isAccessibilitySize {
                        header(now: now)
                        timeZoneNotice(now: now)
                    }
                    // The content slides in the direction of travel when the day or the week changes, and crossfades
                    // when the visits replace the skeleton (docs/09-MOTION.md section 3.10). Stacked, so the old and
                    // the new content share one place while they cross.
                    ZStack(alignment: .top) {
                        content(now: now)
                            .id(viewModel.contentKey)
                            .motionDaySlide(travel: viewModel.travel)
                    }
                    .animation(MotionChange.animation(.slide, policy: policy), value: viewModel.contentKey)
                    .animation(MotionChange.animation(.fade, policy: policy), value: viewModel.isLoading)
                }
                .padding(.bottom, Spacing.lg)
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                if !typeSize.isAccessibilitySize {
                    VStack(spacing: 0) {
                        header(now: now)
                        timeZoneNotice(now: now)
                    }
                    .background(Palette.bg)
                }
            }
            .onChange(of: viewModel.selectedDay) { scroll(proxy, now: now) }
            .onChange(of: viewModel.isLoading) { scroll(proxy, now: now) }
            .onChange(of: viewModel.mode) { scroll(proxy, now: now) }
        }
    }

    private func header(now: Date) -> some View {
        CalendarHeader(
            mode: $viewModel.mode, selectedDay: viewModel.selectedDay, weekDays: viewModel.weekDays, now: now,
            formatters: formatters, onSelectDay: viewModel.select, onStep: viewModel.step,
            onToday: { viewModel.goToToday(now: now) }
        )
    }

    /// Which zone these times are in, when the iPhone is in another one (tz-mismatch-notice). It travels with the
    /// header, so the day scrolled to the current hour never hides it.
    private func timeZoneNotice(now: Date) -> some View {
        TimeZoneNoticeView(placement: .row, formatters: formatters, now: now)
    }

    @ViewBuilder
    private func content(now: Date) -> some View {
        if let message = viewModel.errorMessage {
            ErrorNotice(message: message, actionTitle: "scheduling.tryAgain") { viewModel.startListening() }
                .padding(Spacing.gutter)
                .accessibilityIdentifier("calendar.error")
        } else if viewModel.isLoading {
            loading
        } else if viewModel.mode == .day {
            dayContent(now: now)
        } else {
            weekContent(now: now)
        }
    }

    private var loading: some View {
        VStack(spacing: Spacing.row) {
            Skeleton(height: 72, cornerRadius: Radius.control)
            Skeleton(height: 72, cornerRadius: Radius.control)
            Skeleton(height: 72, cornerRadius: Radius.control)
        }
        .padding(Spacing.gutter)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("scheduling.loading"))
        .accessibilityIdentifier("calendar.loading")
    }

    // MARK: - Day

    private func dayContent(now: Date) -> some View {
        let day = viewModel.selectedDay
        let layout = viewModel.layout(for: day)
        let visits = viewModel.visits(on: day)
        return VStack(alignment: .leading, spacing: Spacing.sm) {
            if layout.isClosed { closedNotice(layout) }
            if visits.isEmpty && !layout.isClosed {
                Text("calendar.day.empty")
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                    .padding(.horizontal, Spacing.gutter)
                    .accessibilityIdentifier("calendar.day.empty")
            }
            if visits.isEmpty || layout.isClosed { addOnThisDay(day) }
            // The list at accessibility sizes has its own Add button and no hours to tap.
            if !typeSize.isAccessibilitySize, viewModel.showsFreeHourHint(on: day, now: now) {
                Text("calendar.day.freeHourHint")
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                    .padding(.horizontal, Spacing.gutter)
                    .accessibilityIdentifier("calendar.day.freeHourHint")
            }
            if typeSize.isAccessibilitySize {
                DayAgendaList(
                    layout: layout, appointments: visits, blocks: viewModel.blocks,
                    clientName: viewModel.clientName(of:), formatters: formatters,
                    onAdd: { agendaSheet = .newAppointment(clientID: nil, startsAt: addTime(on: day)) },
                    onReschedule: { agendaSheet = .reschedule(appointmentID: $0) },
                    onCancel: { agendaSheet = .cancel(appointmentID: $0) }, onEditBlock: editBlock
                )
                .padding(.top, Spacing.sm)
            } else {
                DayTimelineView(
                    layout: layout, appointments: visits, blocks: viewModel.blocks,
                    clientName: viewModel.clientName(of:), now: now, formatters: formatters,
                    hourHeight: dayHourHeight,
                    onTapSlot: { agendaSheet = .newAppointment(clientID: nil, startsAt: $0) },
                    onReschedule: { agendaSheet = .reschedule(appointmentID: $0) },
                    onCancel: { agendaSheet = .cancel(appointmentID: $0) }, onEditBlock: editBlock
                )
                .padding(.top, Spacing.sm)
            }
        }
    }

    /// An empty or closed day says what she can do and gives the button for it, not only the hint to tap an hour
    /// (WORK-25): a closed day has no free hour to tap at all.
    private func addOnThisDay(_ day: Date) -> some View {
        Button { agendaSheet = .newAppointment(clientID: nil, startsAt: addTime(on: day)) } label: {
            Label { Text("calendar.day.add") } icon: { Image(icon: .plus) }
        }
        .buttonStyle(.belloChip(selected: false))
        .padding(.horizontal, Spacing.gutter)
        .accessibilityIdentifier("calendar.day.addButton")
    }

    private func closedNotice(_ layout: CalendarDayLayout) -> some View {
        let title: LocalizedStringKey = layout.dayOff == nil ? "calendar.closed.weekday" : "calendar.closed.dayOff"
        return InlineNotice(style: .info, title: title, message: "calendar.closed.message")
            .padding(.horizontal, Spacing.gutter)
            .accessibilityIdentifier("calendar.closedNotice")
    }

    // MARK: - Week

    @ViewBuilder
    private func weekContent(now: Date) -> some View {
        if typeSize.isAccessibilitySize {
            WeekAgendaList(
                days: viewModel.weekDays, visits: viewModel.visits(on:), clientName: viewModel.clientName(of:),
                now: now, formatters: formatters, onSelectDay: openDay,
                onAdd: { agendaSheet = .newAppointment(clientID: nil, startsAt: addTime(on: $0)) },
                onReschedule: { agendaSheet = .reschedule(appointmentID: $0) },
                onCancel: { agendaSheet = .cancel(appointmentID: $0) }
            )
        } else {
            let scale = viewModel.scale
            let layouts = viewModel.weekDays.map { day in
                CalendarDayLayout.make(
                    day: day, appointments: viewModel.visits(on: day), blocks: viewModel.blocks, scale: scale
                )
            }
            VStack(alignment: .leading, spacing: Spacing.sm) {
                if viewModel.selectedWeekIsEmpty {
                    Text("calendar.week.empty")
                        .font(Typography.meta).foregroundStyle(Palette.ink2)
                        .padding(.horizontal, Spacing.gutter)
                        .accessibilityIdentifier("calendar.week.empty")
                    addOnThisDay(viewModel.selectedDay)
                }
                WeekGridView(
                    layouts: layouts, appointments: viewModel.appointments, clientName: viewModel.clientName(of:),
                    now: now, formatters: formatters, hourHeight: weekHourHeight, onSelectDay: openDay,
                    onTapSlot: { agendaSheet = .newAppointment(clientID: nil, startsAt: $0) },
                    onReschedule: { agendaSheet = .reschedule(appointmentID: $0) },
                    onCancel: { agendaSheet = .cancel(appointmentID: $0) }, onEditBlock: editBlock
                )
                Button { viewModel.mode = .day } label: {
                    Text("calendar.week.useDayView")
                        .font(Typography.metaStrong).foregroundStyle(Palette.roseText)
                        .frame(minHeight: Spacing.touchTarget)
                }
                .padding(.horizontal, Spacing.gutter)
                .accessibilityIdentifier("calendar.week.dayViewButton")
            }
        }
    }

    // MARK: - Toolbar and actions

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItemGroup(placement: .topBarTrailing) {
            Menu {
                // In the menu with its words, so the bar keeps only icons beside the month title (owner, 2026-11-28).
                NavigationLink(value: AgendaRoute.weekGlance) {
                    Label { Text("weekGlance.title") } icon: { Image(icon: .calendar) }
                }
                .accessibilityIdentifier("calendar.weekGlanceButton")
                Button { agendaSheet = .blockTime(day: viewModel.selectedDay) } label: {
                    Label { Text("calendar.toolbar.blockTime") } icon: { Image(icon: .lock) }
                }
                .accessibilityIdentifier("calendar.blockTimeButton")
                Button { agendaSheet = .blockList } label: {
                    Label { Text("blockList.title") } icon: { Image(systemName: "list.bullet") }
                }
                .accessibilityIdentifier("calendar.blockListButton")
            } label: {
                Image(systemName: "ellipsis")
            }
            .accessibilityLabel(Text("calendar.toolbar.more"))
            .accessibilityIdentifier("calendar.moreMenu")
            Button { agendaSheet = .newAppointment(clientID: nil, startsAt: nil) } label: { Image(icon: .plus) }
                .accessibilityLabel(Text("calendar.toolbar.new"))
                .accessibilityIdentifier("calendar.newButton")
        }
    }

    /// A heading in the week opens that day in the day view.
    private func openDay(_ day: Date) {
        viewModel.select(day: day)
        viewModel.mode = .day
    }

    /// The time "Add" on a day of the agenda list offers: the day's first working time, or nine o'clock.
    private func addTime(on day: Date) -> Date {
        let layout = viewModel.layout(for: day)
        return layout.workingWindows.first?.start ?? viewModel.days.date(on: day, minutes: 9 * 60)
    }

    /// A day another tab asked for (This week's rows): shown on the day view, then forgotten.
    private func showAskedDay() {
        guard let day = navigation?.calendarDay else { return }
        navigation?.calendarDay = nil
        viewModel.mode = .day
        viewModel.select(day: day)
    }

    /// A tap on a blocked band opens it to change or remove (WORK-13).
    private func editBlock(_ id: UUID) {
        guard let block = viewModel.blocks.first(where: { $0.id == id }) else {
            // W02: the block went meanwhile (another tap, a sync); the band is about to leave the day.
            toasts.show(AgendaToast.blockGone, kind: .problem)
            return
        }
        agendaSheet = .editBlock(block)
    }

    /// Brings the part of the day she needs to the top: an hour before now today, otherwise her first visit or her
    /// opening hour.
    private func scroll(_ proxy: ScrollViewProxy, now: Date) {
        guard viewModel.mode == .day, !viewModel.isLoading else { return }
        let layout = viewModel.layout(for: viewModel.selectedDay)
        let target: Date
        if layout.window.contains(now), viewModel.days.isSameDay(now, layout.day) {
            target = now.addingTimeInterval(-3_600)
        } else {
            target = layout.visits.first?.interval.start ?? layout.workingWindows.first?.start ?? layout.window.start
        }
        let index = layout.hourMarks.lastIndex { $0 <= target } ?? 0
        proxy.scrollTo("calendar.hour.\(index)", anchor: .top)
    }
}
