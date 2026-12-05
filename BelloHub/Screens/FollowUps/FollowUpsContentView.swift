//
//  FollowUpsContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of the follow-up queue (routine-a items 5, 6 and 12), on the mist: booking requests kept apart with the way
/// to Alerts, the filter in the bar (`FilterMenu`), one row per client under the family of her most urgent reason, what
/// she set aside, and a footer that says where the suggestions come from and that she decides. Every message opens as a
/// sheet with the text ready; nothing is sent by the app (D14). Empty, loading and error states are
/// `ScreenStateView`'s.
struct FollowUpsContentView: View {
    @State private var viewModel: FollowUpsViewModel
    @State private var agendaSheet: AgendaSheet?
    @State private var treatment: TreatmentFlowRequest?
    @State private var recordSheet: RecordSheet?
    /// The visit a reminder's "Open appointment" pushes.
    @State private var openedVisit: UUID?
    @Environment(MessageService.self) private var messages
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @Environment(\.locale) private var locale

    init(viewModel: FollowUpsViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    private var formatters: Formatters { viewModel.settings.formatters(locale: locale) }

    var body: some View {
        // With nobody to follow up, the empty state is the screen and sits in its middle (`CenteredScreen`), under
        // the booking requests row when there are requests.
        TimelineView(.everyMinute) { context in
            let phase = viewModel.phase(now: context.date)
            let requestsRow = requests(
                count: viewModel.requestCount(now: context.date), route: viewModel.requestRoute(now: context.date)
            )
            if phase == .empty {
                CenteredScreen {
                    requestsRow
                    EmptyState(icon: .repeatArrows, title: "followUps.empty.title", message: "followUps.empty.message")
                        .accessibilityIdentifier("followUps.empty")
                }
                // What UI tests wait on to know the queue is open; it was on the intro line, which went (COPY-1).
                .accessibilityIdentifier("followUps.screen")
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: Spacing.row) {
                        requestsRow
                        ScreenStateView(phase: phase, prefix: "followUps", retry: viewModel.retry) {
                            EmptyView()
                        } content: {
                            sections(viewModel.queue(now: context.date))
                        }
                    }
                    .padding(.horizontal, Spacing.gutter)
                    .padding(.bottom, Spacing.lg)
                }
                .accessibilityIdentifier("followUps.screen")
            }
        }
        .toolbar {
            if viewModel.phase(now: Date()) == .content {
                ToolbarItem(placement: .topBarTrailing) { filters(viewModel.queue(now: Date())) }
            }
        }
        // Before the sheets: they do not sit on the mist.
        .environment(\.isOnMist, true)
        .background { MistBackdrop() }
        .navigationTitle(Text("followUpQueue.title"))
        .navigationBarTitleDisplayMode(.inline)
        .refreshable { await viewModel.refreshAsync() }
        .task { viewModel.start() }
        .onChange(of: messages.recentlyOpened) { viewModel.chatsChanged() }
        .agendaSheet(item: $agendaSheet)
        .treatmentFlow(item: $treatment)
        .recordSheet(item: $recordSheet)
        .navigationDestination(item: $openedVisit) { AppointmentView(appointmentID: $0) }
        // The note may have turned its follow-up off: read the queue's notes again.
        .onChange(of: recordSheet) { _, sheet in if sheet == nil { viewModel.chatsChanged() } }
    }

    // MARK: - Sections

    private func sections(_ queue: FollowUpQueue) -> some View {
        let families = queue.sections(viewModel.filter)
        let rows = families.flatMap(\.rows)
        let aside = queue.setAside(viewModel.filter)
        // The rows that come and go (snoozed, dismissed, sent, a new reason) are the only things that move; changing
        // the filter is a different list, so it does not animate (the filter is the context).
        return VStack(alignment: .leading, spacing: 0) {
            // A row may be stale and nothing is blocked: an action line with Try again (D125).
            if viewModel.refreshFailed {
                ActionLine(
                    text: Text(verbatim: String(interface: LocalizedStringResource(
                        "followUpQueue.error.refresh",
                        defaultValue: "Some chats you opened couldn't be read, so a row may be out of date."
                    ))),
                    tone: .attention, actionTitle: Text("clientProfile.error.retry"),
                    identifier: "followUps.refreshError", action: viewModel.chatsChanged
                )
            }
            if rows.isEmpty {
                Text("followUpQueue.filterEmpty")
                    .font(Typography.body).foregroundStyle(Palette.ink2)
                    .padding(.vertical, Spacing.md)
                    .accessibilityIdentifier("followUps.filterEmpty")
                    .motionRow()
            }
            ForEach(families) { family in
                SectionHeader(title: Text(family.filter.label.resolved(in: locale))).motionRow()
                ForEach(family.rows) { item in row(item).motionRow() }
            }
            if !aside.isEmpty { setAside(aside).motionRow() }
            FooterNote(text: "followUpQueue.footer", icon: .info).padding(.top, Spacing.row)
        }
        .motionRows(
            ids: rows.map { "row.\($0.id)" } + aside.map { "aside.\($0.id)" }, context: viewModel.filter
        )
    }

    /// Booking requests need a decision about the agenda, so they are never mixed into the queue: one labelled line
    /// that opens the request itself when there is one (FT-11), else Alerts, where they are answered.
    @ViewBuilder
    private func requests(count: Int, route: AgendaRoute?) -> some View {
        if count > 0 {
            ListCard(dividerInset: 72) {
                if let route {
                    NavigationLink(value: route) { requestsRow(count) }
                        .buttonStyle(.belloRow)
                        .accessibilityIdentifier("followUps.requests")
                } else {
                    Button { navigation?.selection = .alerts } label: { requestsRow(count) }
                        .buttonStyle(.belloRow)
                        .accessibilityIdentifier("followUps.requests")
                }
            }
        }
    }

    private func requestsRow(_ count: Int) -> some View {
        HomeCountRow(
            icon: .calendar, area: .agenda, title: Text("home.today.requests"),
            subtitle: Text("home.today.requests.subtitle"), count: formatters.number(count)
        )
    }

    private func filters(_ queue: FollowUpQueue) -> some View {
        FilterMenu(
            selection: $viewModel.filter, all: .all, options: FollowUpFilter.allCases.filter { $0 != .all },
            label: { filter in
                Text(verbatim: "\(filter.label.resolved(in: locale)) \(formatters.number(queue.count(filter)))")
            },
            identifier: "followUps.filter", optionIdentifier: { "followUps.filter.\($0.rawValue)" }
        )
    }

    private func row(_ row: FollowUpQueue.Row, isSetAside: Bool = false) -> some View {
        FollowUpRow(
            row: row, formatters: formatters, isSetAside: isSetAside,
            onAction: perform, onBook: { agendaSheet = FollowUpBooking.sheet(for: $0) },
            onMarkSent: viewModel.markSent, onSnooze: viewModel.snooze,
            onDismiss: viewModel.dismiss,
            onRestore: viewModel.restore, onFinishClosing: viewModel.finishClosing,
            onOpenVisit: { openedVisit = $0 }
        )
        .overlay(alignment: .bottom) {
            Rectangle().fill(Palette.hairline).frame(height: 1).accessibilityHidden(true)
        }
    }

    private func setAside(_ rows: [FollowUpQueue.Row]) -> some View {
        DisclosureGroup(isExpanded: $viewModel.showsSetAside) {
            VStack(spacing: 0) {
                ForEach(rows) { item in row(item, isSetAside: true).motionRow() }
            }
            .padding(.top, Spacing.sm)
        } label: {
            HStack(spacing: Spacing.xs) {
                Text("followUpQueue.setAside").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Text(verbatim: formatters.number(rows.count)).font(Typography.meta).foregroundStyle(Palette.ink2)
                    .motionNumber(rows.count)
            }
            // On the label: an identifier on the group would replace the rows' own.
            .accessibilityIdentifier("followUps.setAside")
        }
        .tint(Palette.ink)
        .padding(.top, Spacing.sm)
    }

    private func perform(_ action: FollowUpAction) {
        switch action {
        case .sheet(let sheet): agendaSheet = sheet
        case .resumeVisit(let request): treatment = request
        case .record(let sheet): recordSheet = sheet
        }
    }
}
