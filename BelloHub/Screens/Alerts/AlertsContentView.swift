//
//  AlertsContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of the Alerts tab: the permission strip, requests, what her clients sent, the records still owed (each one
/// opens the visit form), and the rows about her next visit and the clients to reach: one card of rows per section on
/// the drifting mist (D166). Empty, loading and error states are `ScreenStateView`'s.
struct AlertsContentView: View {
    @State private var viewModel: AlertsViewModel
    @State private var agendaSheet: AgendaSheet?
    @State private var visitFlow: TreatmentFlowRequest?
    @State private var recordSheet: RecordSheet?
    @State private var clientChoice: ClientChoice?
    @Environment(ProfileService.self) private var profile
    /// Nil in previews; in the app it carries the place a tapped notification opens (`AlertsFocus`).
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @Environment(\.locale) private var locale
    @Environment(\.motionPolicy) private var policy
    @Namespace private var rotorSpace

    /// A mailbox item whose client she is choosing.
    private struct ClientChoice: Identifiable {
        let itemID: String
        let isForm: Bool
        var id: String { itemID }
    }

    init(viewModel: AlertsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    private var formatters: Formatters { viewModel.settings.formatters(locale: locale) }

    var body: some View {
        ScrollViewReader { proxy in
            list
                .onChange(of: navigation?.alertsFocus, initial: true) { showFocus(proxy) }
                .onChange(of: viewModel.mailboxAlerts) { showFocus(proxy) }
                .onChange(of: viewModel.isMailboxSyncing) { showFocus(proxy) }
        }
        .navigationTitle(Text("main.tab.alerts"))
        .toolbarTitleDisplayMode(.inlineLarge)
        .refreshable { await viewModel.refreshAsync() }
        .task { viewModel.start() }
        .onAppear { viewModel.appear() }
        .agendaSheet(item: $agendaSheet)
        .recordSheet(item: $recordSheet)
        .treatmentFlow(item: $visitFlow)
        .belloSheet(item: $clientChoice) { choice in
            ClientPickerSheet { client in
                viewModel.choose(clientID: client.id, for: choice.itemID, isForm: choice.isForm)
            }
        }
        .alert(Text("alerts.mailbox.attach.error"), isPresented: attachFailed) {
            Button(role: .cancel) { viewModel.dismissAttachFailure() } label: { Text("common.close") }
        }
        .alert(Text("alerts.mailbox.checkin.keep.error"), isPresented: keepFailed) {
            Button(role: .cancel) { viewModel.dismissKeepFailure() } label: { Text("common.close") }
        }
    }

    // MARK: - Sections

    private func sections(_ list: AlertsList, inbox: InboxAlerts, now: Date) -> some View {
        let mailbox = viewModel.mailboxAlerts
        let count = viewModel.reachOutCount(now: now)
        let records = viewModel.records(now: now)
        let toClose = viewModel.toClose(now: now)
        let attention = viewModel.attentionAlerts
        let activity = viewModel.activity(now: now)
        let attempts = viewModel.attempts
        // A request that is answered, a check-in that is handled: the row leaves where she can see it. The first
        // list and a load never animate (`motionRows`).
        return VStack(alignment: .leading, spacing: Spacing.row) {
            if !attention.isEmpty { BookingAttentionSection(alerts: attention, formatters: formatters) }
            if !inbox.isEmpty { inboxSection(inbox) }
            bookingNews(activity: activity, attempts: attempts, hasWaitlist: inbox.hasOpenTime, now: now)
            if !mailbox.isEmpty {
                MailboxAlertsSection(alerts: mailbox, formatters: formatters, onAction: handle)
            }
            if !toClose.isEmpty || !records.isEmpty {
                // Where the "records to complete" notification lands (`AlertsFocus.recordsOwed`).
                Color.clear.frame(height: 0).id(AlertsFocus.recordsOwed.anchor).accessibilityHidden(true)
            }
            if !toClose.isEmpty {
                VisitsToCloseSection(
                    visits: toClose, clientNames: viewModel.clientNames, formatters: formatters, now: now,
                    onNoShow: { agendaSheet = .noShowMark(appointmentID: $0) },
                    onCancel: { agendaSheet = .cancel(appointmentID: $0) }
                )
            }
            if !records.isEmpty {
                RecordPendingSection(
                    pending: records, clientNames: viewModel.clientNames, formatters: formatters, now: now,
                    onOpen: { visitFlow = $0.flowRequest }
                )
            }
            if let visit = list.upcomingVisit {
                SectionHeader(title: "alerts.section.comingUp").motionRow()
                AlertListCard(items: [visit], row: upcomingRow)
            }
            if count > 0 {
                SectionHeader(title: "alerts.section.reachOut").motionRow()
                ListCard { reachOutRow(count) }.environment(\.isOnMist, false).motionRow()
            }
        }
        .motionRows(ids: AlertBlockIDs.make(
            list: list, inbox: inbox, mailbox: mailbox, records: records, reachOut: count, toClose: toClose,
            attention: attention, activity: activity, attempts: attempts,
            identities: viewModel.identityQuestions(now: now).map(\.id)
        ))
        .rotors([needsAnswerRotor(attention: attention, inbox: inbox, mailbox: mailbox, now: now)], in: rotorSpace,
                locale: locale)
    }

    /// "Waiting for you" (`AlertsRotorEntries`): row to row through what waits for her, and what is new.
    private func needsAnswerRotor(
        attention: BookingAttentionAlerts, inbox: InboxAlerts, mailbox: MailboxAlerts, now: Date
    ) -> ScreenRotor {
        ScreenRotor(
            title: LocalizedStringResource("rotor.needsAnswer", defaultValue: "Waiting for you"),
            entries: AlertsRotorEntries.needsAnswer(AlertsRotorEntries.Input(
                attention: attention, inbox: inbox, identities: viewModel.identityQuestions(now: now), mailbox: mailbox
            ), locale: locale)
        )
    }

    // MARK: - From your clients

    private func handle(_ action: MailboxAlertAction) {
        switch action {
        case .resolve(let item): viewModel.resolve(item)
        case .importSeen(let id): viewModel.markImportSeen(id: id)
        case .logReaction(let clientID, let appointmentID, let checkinID):
            recordSheet = .incident(
                clientID: clientID, appointmentID: appointmentID,
                prefill: viewModel.incidentPrefill(checkinID: checkinID, locale: locale)
            )
        case .keepCheckin(let item): viewModel.keep(item)
        case .bookCheckVisit(let clientID, let serviceID):
            agendaSheet = .newAppointment(
                clientID: clientID, startsAt: nil,
                prefill: NewAppointmentPrefill(serviceID: serviceID, visitType: .reactionCheck)
            )
        case let .message(id): agendaSheet = .clientMessage(ClientMessageRequest(clientID: id, kind: .general))
        case .exportData(let clientID): recordSheet = .exportRecord(clientID: clientID)
        case .chooseClient(let itemID, let isForm): clientChoice = ClientChoice(itemID: itemID, isForm: isForm)
        case let .confirmClient(id, client, isForm): viewModel.choose(clientID: client, for: id, isForm: isForm)
        }
    }

    /// A tapped notification named a place on this list: scroll to it once it is there. A check-in the mailbox is
    /// still opening is waited for; anything that is not there once the mailbox is done is let go.
    private func showFocus(_ proxy: ScrollViewProxy) {
        guard let navigation, let focus = navigation.alertsFocus else { return }
        let now = Date()
        let owed = !viewModel.toClose(now: now).isEmpty || !viewModel.records(now: now).isEmpty
        if focus.isShown(in: viewModel.mailboxAlerts, recordsOwed: owed) {
            // A scroll is movement: with Reduce Motion it jumps.
            withAnimation(policy.allowsTravel ? Motion.ease() : nil) { proxy.scrollTo(focus.anchor, anchor: .top) }
            navigation.alertsFocus = nil
        } else if !viewModel.isMailboxSyncing, case .recordsOwed = focus {
            navigation.alertsFocus = nil
        }
    }

    private var attachFailed: Binding<Bool> {
        Binding(get: { viewModel.attachFailed }, set: { if !$0 { viewModel.dismissAttachFailure() } })
    }

    private var keepFailed: Binding<Bool> {
        Binding(get: { viewModel.keepFailed }, set: { if !$0 { viewModel.dismissKeepFailure() } })
    }

    // MARK: - Inbox (S8)

    @ViewBuilder
    private func inboxSection(_ inbox: InboxAlerts) -> some View {
        SectionHeader(title: "alerts.section.requests").motionRow()
        // Always whole: they wait for her answer.
        ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
            ForEach(inbox.bookingRequests) { booking in
                BookingRequestAlertRow(booking: booking, formatters: formatters).motionRow()
            }
            ForEach(inbox.reschedules) { request in rescheduleRow(request).motionRow() }
            ForEach(inbox.suggestions) { suggestion in
                SuggestionAlertRow(suggestion: suggestion, formatters: formatters).motionRow()
            }
            if inbox.waitingCount > 0 { waitlistRow(inbox).motionRow() }
        }
        .environment(\.isOnMist, false)
    }

    private func rescheduleRow(_ request: RescheduleRequest) -> some View {
        let who = BidiIsolate.wrap(request.clientName)
        let when = whenText(request.requestedStart)
        return AlertRow(
            icon: .repeatArrows, area: .agenda, title: Text("alerts.reschedule.title"),
            message: Text(spoken: LocalizedStringResource(
                "alerts.reschedule.message", defaultValue: "\(who) asks to move a visit to \(when)."
            ), locale: locale),
            identifier: "alerts.reschedule.\(request.id)",
            opening: .route(.rescheduleRequest(id: request.id), hint: Text("alerts.request.action"))
        )
    }

    private func waitlistRow(_ inbox: InboxAlerts) -> some View {
        AlertRow(
            icon: .clock, area: .agenda,
            title: Text(inbox.hasOpenTime ? "alerts.waitlist.openTitle" : "alerts.waitlist.title"),
            message: Text(spoken: LocalizedStringResource(
                "alerts.waitlist.message", defaultValue: "People waiting: \(inbox.waitingCount)"
            ), locale: locale),
            identifier: "alerts.waitlist", opening: .route(.waitlist, hint: Text("alerts.waitlist.action"))
        )
    }

    /// "Thursday, October 15, 10:00" in the business time zone. The time is not wrapped in a left-to-right isolate:
    /// digits and the colon already stay together in right-to-left text, and the invisible marks made the
    /// accessibility audit measure the line as clipped (pt-BR).
    private func whenText(_ date: Date) -> String {
        "\(formatters.weekdayDayMonth(date)), \(formatters.time(date))"
    }

    private func upcomingRow(_ visit: AgendaDigest.Visit) -> some View {
        let who = BidiIsolate.wrap(visit.client?.name ?? "")
        let time = BidiIsolate.wrapLeftToRight(formatters.time(visit.appointment.startsAt))
        return AlertRow(
            icon: .clock, area: .agenda, title: Text("alerts.upcoming.title"),
            message: Text(spoken: LocalizedStringResource(
                "alerts.upcoming.message",
                defaultValue: "\(who) at \(time). Review what matters before you start."
            ), locale: locale),
            identifier: "alerts.upcoming",
            // The appointment screen holds what matters before she starts (D127).
            opening: .route(.appointment(id: visit.appointment.id), hint: Text("home.next.open"))
        )
    }

    /// One row for the whole follow-up queue: reminders, visits to close, check-ins, returns, clients not back and
    /// birthdays are listed there, once.
    private func reachOutRow(_ count: Int) -> some View {
        let counted = BidiIsolate.wrap(profile.clientTerm.countText(count, in: locale))
        return AlertRow(
            icon: .repeatArrows, area: .messages, title: Text("home.reachOut.title"),
            message: Text(spoken: LocalizedStringResource(
                "alerts.reachOut.message", defaultValue: "Waiting for a message or a decision: \(counted)"
            ), locale: locale),
            identifier: "alerts.reachOut",
            opening: .route(.followUps(.all), hint: Text("home.reachOut.open"))
        )
    }
}

// MARK: - Booking news

private extension AlertsContentView {
    /// What happened to her bookings online: "Is this {client}?" for a phone nobody proved (D82), the clients' own
    /// changes, then paused clients' tries (JOURNEY-07). Outside the type's body: it is long enough.
    @ViewBuilder
    func bookingNews(
        activity: BookingActivity, attempts: [BookingAttemptAlert], hasWaitlist: Bool, now: Date
    ) -> some View {
        let identities = viewModel.identityQuestions(now: now)
        if !identities.isEmpty { UnprovenBookingsCard(questions: identities, formatters: formatters) }
        if !activity.isEmpty {
            BookingActivitySection(
                activity: activity, formatters: formatters, hasWaitlist: hasWaitlist,
                onSeen: viewModel.markSeen, onAllSeen: viewModel.markAllActivitySeen,
                onMessage: { agendaSheet = .message(appointmentID: $0) }
            )
        }
        if !attempts.isEmpty {
            BookingAttemptSection(
                alerts: attempts, formatters: formatters, onSeen: viewModel.markAttemptSeen,
                onMessage: { agendaSheet = .clientMessage(ClientMessageRequest(clientID: $0, kind: .general)) }
            )
        }
    }
}

// MARK: - Screen

private extension AlertsContentView {
    /// With nothing to show, the empty state is the screen and sits in its middle (`CenteredScreen`), under the
    /// permission strip when there is one.
    var list: some View {
        TimelineView(.everyMinute) { context in
            let phase = viewModel.phase(now: context.date)
            if phase == .empty {
                CenteredScreen {
                    permissionNotice
                    EmptyState(icon: .bell, title: "alerts.empty.title", message: "alerts.empty.message")
                        .accessibilityIdentifier("alerts.empty")
                }
                .accessibilityIdentifier("alerts.screen")
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: Spacing.row) {
                        permissionNotice
                        ScreenStateView(phase: phase, prefix: "alerts", retry: viewModel.retry) {
                            EmptyView()
                        } content: {
                            sections(
                                viewModel.list(now: context.date), inbox: viewModel.inboxAlerts(now: context.date),
                                now: context.date
                            )
                        }
                    }
                    .padding(.horizontal, Spacing.gutter)
                    .padding(.bottom, Spacing.lg)
                }
                // The tab's anchor for the UI tests, now that the screen has no intro line (COPY-1).
                .accessibilityIdentifier("alerts.screen")
            }
        }
        // Before the sheets: they do not sit on the mist.
        .environment(\.isOnMist, true)
        .background { MistBackdrop() }
    }

    var permissionNotice: some View {
        NotificationPermissionNotice(
            notice: viewModel.notice, onTurnOn: viewModel.turnOnNotifications, onOpenSettings: viewModel.openSettings
        )
        .environment(\.isOnMist, false)
    }
}
