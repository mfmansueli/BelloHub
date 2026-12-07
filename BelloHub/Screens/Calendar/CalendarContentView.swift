//
//  CalendarContentView.swift
//  BelloHub
//

import SwiftUI

/// The Calendar tab (D118): the large title with Today, the ⋯ menu and +; then the month (a tap opens the month
/// calendar), Day or Week, the week strip and the day's line, which never move; then the days (or weeks) side by
/// side, swiped like pages. A swipe follows the finger; anything else that changes the day (a day of the strip,
/// Today, the month calendar, a deep link, Day or Week) crossfades. The day view is the accessible default; the week
/// grid is the dense exception, and at accessibility text sizes the week becomes a list. At those sizes the header
/// sits at the top of each page instead, so the schedule is not squeezed under it.
struct CalendarContentView: View {
    @State private var viewModel: CalendarViewModel
    private let settings: CalendarSettings

    @State private var agendaSheet: AgendaSheet?
    /// Grows with every change that is not a swipe: the pager is built again on the new page and the two crossfade.
    @State private var jumps = 0
    @ScaledMetric(relativeTo: .body) private var dayHourHeight: CGFloat = 64
    @ScaledMetric(relativeTo: .caption) private var weekHourHeight: CGFloat = 36
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.locale) private var locale
    @Environment(\.motionPolicy) private var policy
    @Environment(\.scenePhase) private var scenePhase
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @Environment(ProfileService.self) private var profile
    @Environment(ToastService.self) private var toasts
    @Environment(BookingSyncService.self) private var inbox: BookingSyncService?
    @Environment(PublishingService.self) private var publishing: PublishingService?
    @Environment(TimeZoneNoticeService.self) private var timeZone: TimeZoneNoticeService?

    init(viewModel: CalendarViewModel, settings: CalendarSettings) {
        _viewModel = State(initialValue: viewModel)
        self.settings = settings
    }

    private var formatters: Formatters { settings.formatters(locale: locale) }

    /// The pager's identity: a new one for every jump and for each mode.
    private var pagerID: String { "\(viewModel.mode.rawValue)-\(jumps)" }

    private var actions: CalendarActions {
        CalendarActions(
            book: { agendaSheet = .newAppointment(clientID: nil, startsAt: $0) },
            reschedule: { agendaSheet = .reschedule(appointmentID: $0) },
            cancel: { agendaSheet = .cancel(appointmentID: $0) },
            editBlock: editBlock,
            openDay: openDay,
            openBookingPage: { navigation?.openMore(QuickAccessItem.bookingPage.path) },
            openHours: { navigation?.openMore(QuickAccessItem.availability.path) },
            showDayView: { viewModel.mode = .day }
        )
    }

    var body: some View {
        TimelineView(.everyMinute) { context in
            screen(now: context.date)
        }
        .background(Palette.bg)
        .navigationTitle(Text("main.tab.calendar"))
        .toolbarTitleDisplayMode(.inlineLarge)
        .toolbar { toolbar }
        .agendaSheet(item: $agendaSheet)
        .onChange(of: navigation?.calendarDay, initial: true) { showAskedDay() }
        // No stopListening on disappear (WORK-12): a visit pushed on this stack, a sheet or another tab hides the
        // calendar for a moment, and stopping there emptied the week, so coming back showed the skeleton again. The
        // listeners end with the ViewModel (its TaskBag), which goes with the signed-in session; appearing again only
        // restarts what is not running.
        .task { viewModel.startListening() }
        // D202: what the web or her other iPhone changed shows while the agenda is in front, without a notification.
        // The task ends when the tab or the app leaves the screen, and starts again (with a read) when it returns.
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            await inbox?.keepFresh()
        }
    }

    // MARK: - Screen

    private func screen(now: Date) -> some View {
        VStack(spacing: 0) {
            if !typeSize.isAccessibilitySize {
                header(day: viewModel.selectedDay, now: now, stripSwipes: true)
                notice(now: now)
            }
            if let message = viewModel.errorMessage {
                ErrorNotice(message: message, actionTitle: "scheduling.tryAgain") { viewModel.startListening() }
                    .padding(Spacing.gutter)
                    .accessibilityIdentifier("calendar.error")
                Spacer(minLength: 0)
            } else {
                // Stacked, so the old pager and the new one share one place while they cross.
                ZStack {
                    pager(now: now)
                        .id(pagerID)
                        .transition(.opacity)
                }
                .animation(MotionChange.animation(.fade, policy: policy), value: pagerID)
            }
        }
    }

    private func pager(now: Date) -> some View {
        CalendarPager(viewModel: viewModel) { page in
            switch viewModel.mode {
            case .day:
                CalendarDayPage(
                    day: page, viewModel: viewModel, now: now, formatters: formatters, hourHeight: dayHourHeight,
                    actions: actions, top: pageTop(day: page, now: now)
                )
            case .week:
                CalendarWeekPage(
                    weekStart: page, viewModel: viewModel, now: now, formatters: formatters,
                    term: profile.clientTerm, hourHeight: weekHourHeight, actions: actions,
                    top: pageTop(day: page, now: now)
                )
            }
        }
        // Pull down on a day or a week: the server's bookings now, filed into the agenda (D202).
        .refreshable { await inbox?.syncAsync() }
    }

    /// At the accessibility sizes the header and the zone notice open each page, on that page's own day.
    @ViewBuilder
    private func pageTop(day: Date, now: Date) -> some View {
        if typeSize.isAccessibilitySize {
            header(day: viewModel.mode == .day ? day : viewModel.selectedDay, now: now, stripSwipes: false)
            notice(now: now)
        }
    }

    private func header(day: Date, now: Date, stripSwipes: Bool) -> some View {
        CalendarHeader(
            mode: modeBinding, day: day, viewModel: viewModel, now: now, formatters: formatters,
            onSelectDay: jump(to:), onShiftWeek: shiftWeek(by:), onChooseDay: jump(to:), onStep: step(by:),
            stripSwipes: stripSwipes, term: profile.clientTerm
        )
        .background(Palette.bg)
    }

    /// The one line under the header (D125): which zone these times are in when the iPhone is in another one
    /// (tz-mismatch-notice), or else the sync line, which used to be a pill above the whole tab. It travels with the
    /// header, so the day scrolled to the current hour never hides it.
    @ViewBuilder
    private func notice(now: Date) -> some View {
        switch CalendarNotice.shown(
            hasError: viewModel.errorMessage != nil,
            showsTimeZone: timeZone?.mismatch(businessZoneID: profile.profile?.timeZoneID, now: now) != nil,
            sync: SyncNotice.current(inbox: inbox, publishing: publishing)
        ) {
        case .timeZone?:
            TimeZoneNoticeView(placement: .calendar, formatters: formatters, now: now)
                .padding(.horizontal, Spacing.gutter)
        case .sync(let sync)?:
            SyncNoticeLine(notice: sync) { navigation?.openMore(QuickAccessItem.bookingPage.path) }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.xs)
        case nil:
            EmptyView()
        }
    }

    private var modeBinding: Binding<CalendarViewModel.Mode> {
        Binding(get: { viewModel.mode }, set: { viewModel.mode = $0 })
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button { jump(to: Date()) } label: { Text("calendar.today") }
                .disabled(viewModel.isShowingToday(now: Date()))
                .accessibilityIdentifier("calendar.todayButton")
        }
        ToolbarSpacer(.fixed, placement: .topBarTrailing)
        ToolbarItemGroup(placement: .topBarTrailing) {
            Menu {
                Button { navigation?.calendarPath.append(AgendaRoute.weekGlance) } label: {
                    Label { Text("weekGlance.title") } icon: { Image(icon: .sparkle) }
                }
                .accessibilityIdentifier("calendar.weekGlanceButton")
                Button { agendaSheet = .blockTime(day: viewModel.selectedDay) } label: {
                    Label { Text("calendar.toolbar.blockTime") } icon: { Image(icon: .lock) }
                }
                .accessibilityIdentifier("calendar.blockTimeButton")
                Button { agendaSheet = .blockList } label: {
                    Label { Text("blockList.title") } icon: { Image(icon: .list) }
                }
                .accessibilityIdentifier("calendar.blockListButton")
            } label: {
                Image(icon: .ellipsis)
            }
            .accessibilityLabel(Text("calendar.toolbar.more"))
            .accessibilityIdentifier("calendar.moreMenu")
            Button { agendaSheet = .newAppointment(clientID: nil, startsAt: nil) } label: { Image(icon: .plus) }
                .accessibilityLabel(Text("calendar.toolbar.new"))
                .accessibilityIdentifier("calendar.newButton")
        }
    }

    // MARK: - Actions

    /// Shows `day` by a jump: the content crossfades (a swipe never comes here).
    private func jump(to day: Date) {
        guard viewModel.select(day: day) != .none else { return }
        jumps += 1
    }

    private func shiftWeek(by weeks: Int) {
        viewModel.shiftWeek(by: weeks)
        jumps += 1
    }

    /// VoiceOver's previous and next, by the mode's page.
    private func step(by steps: Int) {
        viewModel.step(by: steps)
        jumps += 1
    }

    /// A heading in the week opens that day in the day view.
    private func openDay(_ day: Date) {
        viewModel.mode = .day
        jump(to: day)
    }

    /// A day another tab asked for (This week's rows, a notification): shown on the day view, then forgotten.
    private func showAskedDay() {
        guard let day = navigation?.calendarDay else { return }
        navigation?.calendarDay = nil
        openDay(day)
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
}
