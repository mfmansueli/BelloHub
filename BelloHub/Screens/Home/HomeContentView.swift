//
//  HomeContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of Home (2.1, routine-a item 4). Under the greeting (and the rare server lines: offline, waiting, page out
/// of date) the day leads: the first-day page offer if any, then the next visit (or the clear day), then the two
/// everyday starts, "New appointment" and "Register visit", one above the other (HOME-2, D123: owner 2026-11-29, "the
/// card at the top and then the buttons"; HOME-3: the tiles side by side were tried and dropped). Then today's pending
/// items, the records to follow up, the rest of today, one secondary card for everyone to reach out to, and the week.
/// iCloud full is a badge on her avatar, not a banner. While the day loads or fails, the starts sit under that state,
/// so they are never missing. The digest is rebuilt every minute (`TimelineView`), so "in 1 h 20 min" and the visits
/// that have already passed stay true while the screen is open. Empty, loading and error states are
/// `ScreenStateView`'s.
struct HomeContentView: View {
    @State private var viewModel: HomeViewModel
    private let settings: CalendarSettings

    @State private var agendaSheet: AgendaSheet?
    @State private var visitFlow: TreatmentFlowRequest?
    @State private var recordSheet: RecordSheet?
    @State private var picksClient = false
    @State private var showsQuickAccess = false
    /// "See plans" on the free-registration card (FT-12).
    @State private var showsPlan = false
    @Environment(ProfileService.self) private var profile
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @Environment(SyncStatusService.self) private var iCloud: SyncStatusService?
    @Environment(BookingSyncService.self) private var inbox: BookingSyncService?
    @Environment(PublishingService.self) private var publishing: PublishingService?
    @Environment(TimeZoneNoticeService.self) private var timeZone: TimeZoneNoticeService?
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var typeSize
    @Namespace private var rotorSpace

    init(viewModel: HomeViewModel, settings: CalendarSettings) {
        _viewModel = State(initialValue: viewModel)
        self.settings = settings
    }

    private var formatters: Formatters { settings.formatters(locale: locale) }

    var body: some View {
        ScrollView {
            TimelineView(.everyMinute) { context in
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    header(now: context.date)
                    notices(now: context.date)
                    ScreenStateView(phase: viewModel.phase, prefix: "home", rows: 3, retry: viewModel.retry) {
                        EmptyView()
                    } content: {
                        let digest = viewModel.digest(now: context.date)
                        sections(digest, now: context.date)
                            .rotors([visitsRotor(digest)], in: rotorSpace, locale: locale)
                    }
                    if viewModel.phase != .content { shortcuts }
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.lg)
        }
        .background(Palette.bg)
        // The greeting is the page title (owner, 2026-11-28): no "Home" bar above it, so the day starts at the top.
        // The title stays for VoiceOver's screen name and the back button of pushed screens.
        .navigationTitle(Text("home.title"))
        .toolbarVisibility(.hidden, for: .navigationBar)
        .refreshable { await viewModel.refreshAsync() }
        .task { viewModel.start() }
        .agendaSheet(item: $agendaSheet)
        .treatmentFlow(item: $visitFlow)
        .recordSheet(item: $recordSheet)
        // The note may have turned its follow-up off (JOURNEY-14): read the queue again.
        .onChange(of: recordSheet) { _, sheet in if sheet == nil { viewModel.retry() } }
        .belloSheet(isPresented: $showsQuickAccess) { QuickAccessSheet() }
        .belloSheet(isPresented: $showsPlan) { PaywallSheet(mode: .plan) }
        .belloSheet(isPresented: $picksClient) {
            ClientPickerSheet { client in visitFlow = TreatmentFlowRequest(clientID: client.id) }
        }
    }

    // MARK: - Shortcuts

    /// The two ways a day starts: booking someone, or writing down a visit that just happened (a walk-in, a visit
    /// with no booking). Always one above the other at full width (HOME-3, D123): the owner tried them as two tiles
    /// side by side and preferred the stacked buttons, whose labels read as one line in every language.
    private var shortcuts: some View {
        VStack(spacing: Spacing.sm) {
            Button { agendaSheet = .newAppointment(clientID: nil, startsAt: nil) } label: {
                Label { Text("home.quick.newAppointment") } icon: { Image(icon: .plus) }
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.belloPrimary)
            .accessibilityIdentifier("home.quick.newAppointment")
            Button { picksClient = true } label: {
                Label { Text("home.quick.registerVisit") } icon: { Image(icon: .compose) }
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("home.quick.registerVisit")
        }
    }

    // MARK: - Header

    private func header(now: Date) -> some View {
        HStack(alignment: .top, spacing: Spacing.row) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                greeting(now: now)
                    .font(Typography.screenTitle)
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("home.greeting")
                Text(verbatim: formatters.weekdayDayMonth(now))
                    .font(Typography.body)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("home.date")
            }
            Spacer(minLength: Spacing.sm)
            if let person = profile.profile { quickAccessButton(person) }
        }
    }

    /// Her avatar opens the quick access sheet: profile, booking link and the settings she reaches for most. Smaller
    /// at the largest text sizes, never hidden, so the sheet is always one tap away. While iCloud is full it carries
    /// the amber cloud badge, and VoiceOver says so; the sheet's profile card has the line that opens Privacy (HOME-2).
    private func quickAccessButton(_ person: ProfessionalProfile) -> some View {
        Button { showsQuickAccess = true } label: {
            PhotoAvatar(name: person.displayName, ownerID: person.id, size: avatarSize)
                .warningBadge(.cloud, isShown: iCloudIsFull, diameter: avatarSize)
                .frame(minWidth: Spacing.touchTarget, minHeight: Spacing.touchTarget)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("quickAccess.title"))
        .accessibilityValue(iCloudIsFull ? Text("syncNotice.iCloudFull") : Text(verbatim: ""))
        .accessibilityHint(Text("quickAccess.hint"))
        .accessibilityIdentifier("home.avatarButton")
    }

    private var avatarSize: CGFloat { typeSize.isAccessibilitySize ? 44 : 48 }

    private var iCloudIsFull: Bool {
        iCloud.map { ICloudSyncLines.showsFullNotice($0.status) } ?? false
    }

    // MARK: - Sections

    /// A clear day leads with the empty state and keeps the pending items and the queue right under it; a busy day
    /// leads with the next visit, today's pending items and the agenda, and the queue waits below.
    @ViewBuilder
    private func sections(_ digest: AgendaDigest, now: Date) -> some View {
        let pending = viewModel.pending(digest: digest, now: now)
        let records = viewModel.records(now: now)
        let toClose = viewModel.toClose(now: now)
        let reachOut = viewModel.reachOut(now: now)
        let showsPageOffer = viewModel.showsPageOffer
        let registrationCard = viewModel.registrationCard(now: now)
        // One container for the blocks that come and go, so a visit that is confirmed, moved or cancelled enters or
        // leaves where she can see it (docs/09-MOTION.md section 3.10). The loading and the first list never animate.
        VStack(alignment: .leading, spacing: Spacing.lg) {
            // First day: nothing brings a first online booking closer than putting her page online (HOME-01).
            if showsPageOffer { pageOfferCard }
            lead(digest)
            shortcuts
            if !pending.isEmpty {
                HomeTodayCard(
                    pending: pending, formatters: formatters,
                    onBookingRequests: { openRequests(now: now) },
                    onTurnOnNotifications: viewModel.turnOnNotifications
                )
                .motionRow()
            }
            // Before the records: closing a visit as completed is what puts it in "To follow up".
            if !toClose.isEmpty {
                VisitsToCloseSection(
                    visits: toClose, clientNames: viewModel.clientNames, formatters: formatters, now: now,
                    limit: HomeBlockIDs.toCloseShown,
                    onNoShow: { agendaSheet = .noShowMark(appointmentID: $0) },
                    onCancel: { agendaSheet = .cancel(appointmentID: $0) },
                    onSeeAll: { navigation?.selection = .alerts }
                )
            }
            if !records.isEmpty {
                HomeRecordsCard(
                    pending: records, clientNames: viewModel.clientNames, formatters: formatters, now: now,
                    onOpen: { visitFlow = $0.flowRequest }, onSeeAll: { navigation?.selection = .alerts }
                )
                .motionRow()
            }
            if !digest.restOfToday.isEmpty { restOfToday(digest, now: now).motionRow() }
            if let registrationCard { registrationCardView(registrationCard, now: now).motionRow() }
            if !reachOut.isEmpty {
                HomeReachOutCard(reachOut: reachOut, formatters: formatters, onAction: perform).motionRow()
            }
            weekRow(digest)
        }
        .motionRows(ids: HomeBlockIDs.make(
            digest: digest, pending: pending, records: records, reachOut: reachOut, toClose: toClose,
            showsPageOffer: showsPageOffer, registrationCard: registrationCard
        ))
    }

    /// One request opens itself; several are answered on Alerts (HOME-09).
    private func openRequests(now: Date) {
        if let route = viewModel.requestRoute(now: now) {
            navigation?.homePath.append(route)
        } else {
            navigation?.selection = .alerts
        }
    }

    /// A reach-out row's own action, the same as in the follow-up queue (HOME-09).
    private func perform(_ action: FollowUpAction) {
        switch action {
        case .sheet(let sheet): agendaSheet = sheet
        case .resumeVisit(let request): visitFlow = request
        case .record(let sheet): recordSheet = sheet
        }
    }

    private var pageOfferCard: some View {
        HomePageOfflineCard(
            step: viewModel.pageOfferStep, onGoOnline: viewModel.goOnline, onOpenBookingPage: openBookingPage
        )
        .motionRow()
    }

    /// The booking page settings, on the More tab (the one screen of that setting), where Go online is.
    private func openBookingPage() {
        navigation?.openMore(QuickAccessItem.bookingPage.path)
    }

    /// The clear day, or the next visit on the hero card.
    @ViewBuilder
    private func lead(_ digest: AgendaDigest) -> some View {
        if digest.isDayClear {
            EmptyState(icon: .calendar, title: "home.empty.title", message: "home.empty.message")
                .accessibilityIdentifier("home.empty")
                .motionRow()
        } else if let next = digest.nextVisit {
            HomeNextVisitCard(
                digest: digest, visit: next, formatters: formatters,
                onBeforeYouStart: { agendaSheet = .beforeYouStart(appointmentID: next.appointment.id) },
                onRunningLate: { agendaSheet = .runningLate(appointmentID: next.appointment.id) },
                // Late is for today only (JOURNEY-05): the next visit can be days away.
                showsRunningLate: digest.nextIsToday && next.appointment.status.holdsTime
            )
            .motionRow()
        }
    }

    private func restOfToday(_ digest: AgendaDigest, now: Date) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // The title and the count share the line only while both fit whole (ROW-1).
            LabelValueLayout(spacing: Spacing.row) {
                Text("home.rest.title")
                    .font(Typography.section).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(LocalizedStringResource("home.rest.left", defaultValue: "\(restLeft(digest)) left")
                    .localized(in: locale))
                    .font(Typography.metaStrong).foregroundStyle(Palette.roseDeepText)
                    .motionNumber(restLeft(digest))
                    .accessibilityIdentifier("home.rest.left")
            }
            .padding(.bottom, Spacing.row)
            ListCard(dividerInset: 76) {
                ForEach(HomeBlockIDs.shown(digest.restOfToday, limit: HomeBlockIDs.restShown)) { visit in
                    HomeVisitRow(visit: visit, formatters: formatters).motionRow()
                }
                // D108: three visits at most; the whole day is Calendar's.
                if HomeBlockIDs.showsSeeAll(count: digest.restOfToday.count, limit: HomeBlockIDs.restShown) {
                    Button { navigation?.openCalendar(on: now) } label: {
                        HomeCountRow(
                            icon: .calendar, tone: .sage, title: Text("home.seeAll"),
                            count: formatters.number(digest.restOfToday.count)
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("home.rest.seeAll")
                }
            }
        }
    }

    /// How many of the other visits of today still wait (the next one is on the hero card).
    private func restLeft(_ digest: AgendaDigest) -> Int {
        digest.restOfToday.filter { $0.appointment.status.holdsTime }.count
    }

    /// The week in one row: its open slots, and the way into Week at a glance (the tiles that repeated the agenda and
    /// the queue are gone).
    private func weekRow(_ digest: AgendaDigest) -> some View {
        ListCard(dividerInset: 72) {
            NavigationLink(value: AgendaRoute.weekGlance) {
                HomeCountRow(
                    icon: .calendar, tone: .sage, title: Text("weekGlance.title"),
                    subtitle: Text("weekGlance.tile.openSlots"), count: formatters.number(digest.week.openSlotCount)
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.quick.weekGlance")
        }
    }
}

// MARK: - Notices

private extension HomeContentView {
    /// One place for notices under the greeting (D125): the one that weighs most, and "N notices" for the rest. Nothing
    /// at all on a quiet day, so the stack keeps its spacing.
    @ViewBuilder
    func notices(now: Date) -> some View {
        let notices = HomeNotices.ordered(
            sync: SyncNotice.current(inbox: inbox, publishing: publishing), hoursFailed: viewModel.hoursFailed,
            showsTimeZone: timeZone?.mismatch(businessZoneID: profile.profile?.timeZoneID, now: now) != nil
        )
        if !notices.isEmpty {
            NoticeStack(notices: notices, identifier: "home.notices") { notice in
                switch notice {
                case .timeZone:
                    // The iPhone's zone differs from the business zone (tz-mismatch-notice): the row and its menu.
                    TimeZoneNoticeView(placement: .home, formatters: formatters, now: now)
                case .hoursFailed:
                    ActionLine(
                        text: Text("home.hoursError"), tone: .attention, actionTitle: Text("scheduling.tryAgain"),
                        identifier: "home.hoursError", action: viewModel.retry
                    )
                case .sync(let sync):
                    SyncNoticeLine(notice: sync, onOpenBookingPage: openBookingPage)
                }
            }
        }
    }
}

// MARK: - Spoken words

private extension HomeContentView {
    func greeting(now: Date) -> Text {
        let name = profile.profile?.firstName ?? ""
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = settings.timeZone
        switch DayGreeting.at(now, calendar: calendar) {
        case .morning:
            return Text(spoken: LocalizedStringResource(
                "home.greeting.morning", defaultValue: "Good morning, \(name)"
            ), locale: locale)
        case .afternoon:
            return Text(spoken: LocalizedStringResource(
                "home.greeting.afternoon", defaultValue: "Good afternoon, \(name)"
            ), locale: locale)
        case .evening:
            return Text(spoken: LocalizedStringResource(
                "home.greeting.evening", defaultValue: "Good evening, \(name)"
            ), locale: locale)
        }
    }

    /// "Appointments" (`HomeRotorEntries`): the next visit, then the rest of today.
    func visitsRotor(_ digest: AgendaDigest) -> ScreenRotor {
        ScreenRotor(
            title: LocalizedStringResource("rotor.visits", defaultValue: "Appointments"),
            entries: HomeRotorEntries.visits(digest, formatters: formatters)
        )
    }
}

// MARK: - Registration card

private extension HomeContentView {
    /// The free-registration card, or the held new clients' card in its place (D61).
    @ViewBuilder
    func registrationCardView(_ card: RegistrationNudge.Card, now: Date) -> some View {
        if case .held(let held) = card {
            HomeHeldClientsCard(
                held: held, term: profile.clientTerm, onSeePlans: { showsPlan = true },
                onSeeRequests: { openHeldRequests(held) },
                onDismiss: { viewModel.dismissRegistrationCard(card, now: now) }
            )
        } else {
            HomeRegistrationCard(
                card: card, limit: viewModel.registrationLimit, onSeePlans: { showsPlan = true },
                onDismiss: { viewModel.dismissRegistrationCard(card, now: now) }
            )
        }
    }

    /// The one held request opens itself; several are on Alerts, with the other requests.
    func openHeldRequests(_ held: HeldNewClients) {
        if let id = held.singleRequestID {
            navigation?.homePath.append(AgendaRoute.bookingRequest(id: id))
        } else {
            navigation?.selection = .alerts
        }
    }
}
