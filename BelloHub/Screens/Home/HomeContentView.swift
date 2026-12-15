//
//  HomeContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of Home (2.1, D162): the greeting over the mist and, under it, the one notice that weighs most (the page
/// offer is one of them). Then the day: the next visit (or the clear day), the round actions, the rest of today,
/// everything that waits in one list, one other offer, and the week. The digest is rebuilt every minute
/// (`TimelineView`), so "in 1 h 20 min" and the visits that have already passed stay true while the screen is open.
/// Book and Register are never missing, also while the day loads or fails.
struct HomeContentView: View {
    @State private var viewModel: HomeViewModel
    private let settings: CalendarSettings

    @State private var agendaSheet: AgendaSheet?
    @State private var visitFlow: TreatmentFlowRequest?
    @State private var picksClient = false
    @State private var showsQuickAccess = false
    /// "See plans" on the free-registration card (FT-12).
    @State private var showsPlan = false
    /// "Set prices" on the page card (H2, D261).
    @State private var showsSetPrices = false
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile
    @Namespace private var rotorSpace

    init(viewModel: HomeViewModel, settings: CalendarSettings) {
        _viewModel = State(initialValue: viewModel)
        self.settings = settings
    }

    private var formatters: Formatters { settings.formatters(locale: locale) }

    var body: some View {
        ScrollView {
            TimelineView(.everyMinute) { context in
                let offer = viewModel.offer(digest: viewModel.digest(now: context.date), now: context.date)
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    HomeHeader(now: context.date, formatters: formatters) { showsQuickAccess = true }
                    HomeNoticeLine(
                        hoursFailed: viewModel.hoursFailed, page: offer?.pageStep, formatters: formatters,
                        now: context.date, onRetry: viewModel.retry, onGoOnline: viewModel.goOnline,
                        onOpenBookingPage: openBookingPage, onSetPrices: { showsSetPrices = true },
                        onSeeMissing: openMissing
                    )
                    day(now: context.date, offer: offer)
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.lg)
        }
        // Before the sheets: they do not sit on the mist.
        .environment(\.isOnMist, true)
        .background { MistBackdrop() }
        // The greeting is the page title (owner, 2026-11-28): no "Home" bar above it, so the day starts at the top.
        // The title stays for VoiceOver's screen name and the back button of pushed screens.
        .navigationTitle(Text("home.title"))
        .toolbarVisibility(.hidden, for: .navigationBar)
        .refreshable { await viewModel.refreshAsync() }
        .task { viewModel.start() }
        .agendaSheet(item: $agendaSheet)
        .treatmentFlow(item: $visitFlow)
        .belloSheet(isPresented: $showsQuickAccess) { QuickAccessSheet() }
        .belloSheet(isPresented: $showsPlan) { PaywallSheet(door: .plan) }
        .belloSheet(isPresented: $showsSetPrices) { SetPricesView() }
        .belloSheet(isPresented: $picksClient) {
            ClientPickerSheet(title: "formSend.who.title") { client in
                visitFlow = TreatmentFlowRequest(clientID: client.id)
            }
        }
    }

    // MARK: - The day

    @ViewBuilder
    private func day(now: Date, offer: HomeOffer?) -> some View {
        switch viewModel.phase {
        case .loading:
            HomeLoadingView { starts }
        case .failed:
            ScreenStateView(phase: viewModel.phase, prefix: "home", retry: viewModel.retry) {
                EmptyView()
            } content: {
                EmptyView()
            }
            starts
        case .empty, .content:
            let digest = viewModel.digest(now: now)
            sections(digest, offer: offer, now: now).rotors([visitsRotor(digest)], in: rotorSpace, locale: locale)
        }
    }

    /// With no day to read: Book and Register.
    private var starts: some View {
        HomeActionRow(moment: HomeMoment()) { perform($0, visit: nil) }
    }

    private func sections(_ digest: AgendaDigest, offer: HomeOffer?, now: Date) -> some View {
        let toSort = viewModel.toSort(now: now)
        // One container for the blocks that come and go, so a visit that is confirmed, moved or cancelled enters or
        // leaves where she can see it (docs/09-MOTION.md section 3.10). The loading and the first list never animate.
        return VStack(alignment: .leading, spacing: Spacing.lg) {
            lead(digest, now: now)
            if !digest.restOfToday.isEmpty {
                HomeTodayTimeline(visits: digest.restOfToday, formatters: formatters) {
                    navigation?.openCalendar(on: now)
                }
                .motionRow()
            }
            if !toSort.isEmpty {
                HomeToSortSection(
                    toSort: toSort, clientNames: viewModel.clientNames, formatters: formatters, now: now,
                    actions: toSortActions(now: now), onSeeAlerts: { navigation?.selection = .alerts }
                )
                .motionRow()
            }
            if let offer, offer.pageStep == nil { offerSection(offer, now: now) }
            HomeWeekRow(openSlots: digest.week.openSlotCount)
        }
        .motionRows(ids: HomeBlockIDs.make(digest: digest, toSort: toSort, offer: offer))
    }

    /// The clear day, or the next visit on the hero card; under them, the round actions.
    @ViewBuilder
    private func lead(_ digest: AgendaDigest, now: Date) -> some View {
        let moment = HomeMoment(digest)
        if digest.isDayClear {
            EmptyState(icon: .calendar, title: "home.empty.title", message: "home.empty.message")
                .accessibilityIdentifier("home.empty")
                .motionRow()
            if let link = viewModel.liveLink { shareLinkButton(link) }
        } else if let next = digest.nextVisit {
            HomeNextVisitSection(viewModel: viewModel, moment: moment, visit: next, formatters: formatters, now: now)
                .motionRow()
        }
        HomeActionRow(moment: moment, firstName: digest.nextVisit?.client?.firstName ?? "") {
            perform($0, visit: digest.nextVisit)
        }
    }

    /// HOME-01: a clear day with her page online, so the day's next step is to share her link (the system sheet).
    private func shareLinkButton(_ link: BookingLink) -> some View {
        ClientLinkShareButton(message: ClientLinkMessage(
            sentence: ShareTexts(profile: profile.profile, link: link).shareMessage, url: link.url
        )) {
            Label { Text("shareLink.title") } icon: { Image(icon: .share) }
        }
        .buttonStyle(.belloSecondary)
        .accessibilityIdentifier("home.empty.shareLink")
    }

    private func offerSection(_ offer: HomeOffer, now: Date) -> some View {
        HomeOfferSection(
            offer: offer, viewModel: viewModel, now: now,
            actions: HomeOfferSection.Actions(
                onSeePlans: { showsPlan = true }, onHeldRequests: openHeldRequests, onOpenBookingPage: openBookingPage
            )
        )
        .motionRow()
    }

    /// "Appointments" (`HomeRotorEntries`): the next visit, then the rest of today.
    private func visitsRotor(_ digest: AgendaDigest) -> ScreenRotor {
        ScreenRotor(
            title: LocalizedStringResource("rotor.visits", defaultValue: "Appointments"),
            entries: HomeRotorEntries.visits(digest, formatters: formatters)
        )
    }
}

// MARK: - Actions

private extension HomeContentView {
    func perform(_ action: HomeAction, visit: AgendaDigest.Visit?) {
        switch action {
        case .open:
            guard let visit else { return }
            navigation?.homePath.append(AgendaRoute.appointment(id: visit.appointment.id))
        case .book:
            agendaSheet = .newAppointment(clientID: nil, startsAt: nil)
        case .register:
            register(visit)
        case .late:
            guard let visit else { return }
            agendaSheet = .runningLate(appointmentID: visit.appointment.id)
        }
    }

    /// During a visit it writes down that visit; otherwise it asks for whom (a walk-in, a visit with no booking).
    func register(_ visit: AgendaDigest.Visit?) {
        guard let visit, let client = visit.client, HomePrimaryAction.at(currentMoment) == .register else {
            picksClient = true
            return
        }
        visitFlow = TreatmentFlowRequest(
            clientID: client.id, appointmentID: visit.appointment.id, serviceID: visit.appointment.serviceID
        )
    }

    private var currentMoment: HomeMoment { HomeMoment(viewModel.digest(now: Date())) }

    func toSortActions(now: Date) -> HomeToSortRow.Actions {
        HomeToSortRow.Actions(
            onRequests: { openRequests(now: now) },
            onVisitsToClose: openOwed,
            onRecord: { visitFlow = $0.flowRequest },
            onRecords: openOwed,
            onAnswers: { navigation?.openClientsToReview() },
            onNoShow: { agendaSheet = .noShowMark(appointmentID: $0) },
            onCancel: { agendaSheet = .cancel(appointmentID: $0) }
        )
    }

    /// Alerts, on the visits to close and the records to complete.
    func openOwed() {
        navigation?.open(NotificationDestination(tab: .alerts, screen: .alertsFocus(.recordsOwed)))
    }

    /// One request opens itself; several are answered on Alerts (HOME-09).
    func openRequests(now: Date) {
        if let route = viewModel.requestRoute(now: now) {
            navigation?.homePath.append(route)
        } else {
            navigation?.selection = .alerts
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

    /// The booking page settings, on the More tab (the one screen of that setting), where Go online is.
    func openBookingPage() {
        navigation?.openMore([.bookingPage])
    }

    /// "See what's missing" (H2): Booking page, on its list with the missing rows lit (D261).
    func openMissing() {
        navigation?.bookingPageReveal = MissingReveal(warns: true)
        openBookingPage()
    }
}
