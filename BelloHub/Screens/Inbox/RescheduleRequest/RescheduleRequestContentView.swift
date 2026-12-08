//
//  RescheduleRequestContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 2.11: the visit as it is and the time the client asks for (with what her calendar holds then), the
/// client's note, how close to the visit the request came against her free-change window, and Decline / Move the
/// visit. A taken time offers Choose another time (3.4 Reschedule of the visit, HOME-06); a visit canceled or moved
/// since the client asked closes the request (JOURNEY-16).
struct RescheduleRequestContentView: View {
    @State private var viewModel: RescheduleRequestViewModel
    @State private var agendaSheet: AgendaSheet?
    let settings: CalendarSettings
    @Environment(\.locale) private var locale

    init(viewModel: RescheduleRequestViewModel, settings: CalendarSettings) {
        _viewModel = State(initialValue: viewModel)
        self.settings = settings
    }

    private var formatters: Formatters { settings.formatters(locale: locale) }

    var body: some View {
        content
            .background(Palette.bg)
            .navigationTitle(Text("rescheduleRequest.title"))
            .navigationBarTitleDisplayMode(.inline)
            .refreshable { await viewModel.refreshAsync() }
            // TS-04: the outcome notice shows the answer; VoiceOver hears it once it reached the server.
            .onChange(of: viewModel.phase) { old, new in viewModel.phaseChanged(from: old, to: new) }
            .task { await viewModel.loadAsync() }
            .agendaSheet(item: $agendaSheet)
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .loading:
            ScrollView { ListLoadingView(rows: 2).padding(Spacing.gutter) }
                .accessibilityIdentifier("rescheduleRequest.loading")
        case .missing:
            EmptyState(icon: .bell, title: "inbox.missing.title", message: "inbox.missing.message")
                .accessibilityIdentifier("rescheduleRequest.missing")
                .centeredOnScreen()
        default:
            if let request = viewModel.request { details(request) }
        }
    }

    private func details(_ request: RescheduleRequest) -> some View {
        let name = BidiIsolate.wrap(request.clientName)
        let minutes = Int(request.requestedEnd.timeIntervalSince(request.requestedStart) / 60)
        return ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                Text(spoken: LocalizedStringResource(
                    "rescheduleRequest.subtitle",
                    defaultValue: "\(name) asked to move a visit. Nothing changes until you say yes."
                ), locale: locale)
                .font(Typography.body).foregroundStyle(Palette.ink2)
                RequestSummaryCard(
                    clientName: request.clientName, clientID: viewModel.clientID,
                    serviceLine: "\(request.serviceName) · \(formatters.minutes(max(minutes, 0)))",
                    note: request.note, identifier: "rescheduleRequest"
                ) {
                    times(request)
                }
                notices(request)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.bottom, Spacing.lg)
        }
        .safeAreaInset(edge: .bottom) {
            if viewModel.phase == .slotTaken {
                // HOME-06: the asked time is gone, so the primary answer becomes moving the visit to a time she picks.
                RequestAnswerBar(
                    primaryTitle: Text("rescheduleRequest.chooseOther"), identifierPrefix: "rescheduleRequest.taken",
                    canAccept: viewModel.visitID != nil, onDecline: viewModel.decline, onAccept: chooseAnotherTime
                )
            } else if viewModel.phase.canAnswer {
                RequestAnswerBar(
                    primaryTitle: Text("rescheduleRequest.accept"), identifierPrefix: "rescheduleRequest",
                    onDecline: viewModel.decline, onAccept: viewModel.accept
                )
            }
        }
    }

    private func times(_ request: RescheduleRequest) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("rescheduleRequest.now").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                Text(spoken: range(request.currentStart, request.currentEnd), locale: locale)
                    .font(Typography.body).foregroundStyle(Palette.ink2)
                    .strikethrough(strikesCurrentTime)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("rescheduleRequest.current")
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("rescheduleRequest.asksFor").font(Typography.metaStrong).foregroundStyle(Palette.sageText)
                Text(spoken: range(request.requestedStart, request.requestedEnd), locale: locale)
                    .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                if viewModel.phase == .open, let check = viewModel.requestedTime { calendarLine(check) }
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("rescheduleRequest.requested")
        }
    }

    /// The current time is struck through while the move is still possible or done, not once it is off.
    private var strikesCurrentTime: Bool {
        [.open, .slotTaken, .sending, .accepted].contains(viewModel.phase)
    }

    private func calendarLine(_ check: RequestedTimeCheck) -> some View {
        let text: LocalizedStringKey = switch check {
        case .free: "rescheduleRequest.calendar.free"
        case .otherVisit: "rescheduleRequest.calendar.otherVisit"
        case .blocked: "rescheduleRequest.calendar.blocked"
        }
        return Label(text, systemImage: (check == .free ? Icon.checkCircle : Icon.alert).symbolName)
            .font(Typography.meta)
            .foregroundStyle(check == .free ? Palette.ink2 : Palette.roseText)
            .accessibilityIdentifier("rescheduleRequest.calendar.\(String(describing: check))")
    }

    // MARK: - Notices

    /// One slot under the header (D125, `RescheduleRequestNotices`): the first notice, the rest behind "N notices".
    private func notices(_ request: RescheduleRequest) -> some View {
        let notices = RescheduleRequestNotices.ordered(
            phase: viewModel.phase, hasError: viewModel.errorMessage != nil, isLate: viewModel.timing?.isLate == true
        )
        return NoticeStack(notices: notices, identifier: "rescheduleRequest.notices") { notice in
            switch notice {
            case .error:
                if let message = viewModel.errorMessage {
                    ErrorNotice(message: message).accessibilityIdentifier("rescheduleRequest.error")
                }
            case .slotTaken:
                StatusLine(
                    title: Text("rescheduleRequest.slotTaken.title"), text: Text("rescheduleRequest.slotTaken.message"),
                    icon: .info
                )
                .accessibilityIdentifier("rescheduleRequest.slotTaken")
            case .closed:
                closedNotice(request)
            case .late:
                if let timing = viewModel.timing { lateNotice(timing) }
            case .outcome:
                RequestOutcomeNotice(
                    phase: viewModel.phase, acceptedText: "rescheduleRequest.accepted",
                    declinedText: "rescheduleRequest.declined", isWaitingForNetwork: viewModel.isWaitingForNetwork,
                    identifier: "rescheduleRequest.outcome", answeredElsewhere: viewModel.answeredElsewhere
                )
            }
        }
    }

    private func closedNotice(_ request: RescheduleRequest) -> some View {
        let name = BidiIsolate.wrap(request.clientName)
        return StatusLine(
            title: Text("rescheduleRequest.closed.title"),
            text: Text(spoken: LocalizedStringResource(
                "rescheduleRequest.closed.message",
                defaultValue: "The visit was canceled or moved after \(name) asked."
            ), locale: locale),
            icon: .lock
        )
        .accessibilityIdentifier("rescheduleRequest.closed")
    }

    private func chooseAnotherTime() {
        guard let visitID = viewModel.visitID else { return }
        agendaSheet = .reschedule(appointmentID: visitID)
    }

    private func range(_ start: Date, _ end: Date) -> LocalizedStringResource {
        LocalizedStringResource(
            "inbox.timeRange",
            defaultValue: """
            \(formatters.weekdayDayMonth(start)) · \(BidiIsolate.wrapLeftToRight(formatters.time(start))) to \
            \(BidiIsolate.wrapLeftToRight(formatters.time(end)))
            """
        ).localized(in: locale)
    }

    /// Her own rule, so a status line: amber overstated it before D125.
    private func lateNotice(_ timing: RescheduleTiming) -> some View {
        let before = formatters.duration(minutes: timing.minutesBefore)
        let window = formatters.duration(minutes: (timing.freeWindowHours ?? 0) * 60)
        return StatusLine(
            title: Text(spoken: LocalizedStringResource(
                "rescheduleRequest.timing.title", defaultValue: "Asked \(before) before the visit"
            ), locale: locale),
            text: Text(spoken: LocalizedStringResource(
                "rescheduleRequest.timing.rule",
                defaultValue: "Your rule: free changes up to \(window) before, then clients send a request."
            ), locale: locale),
            icon: .clock
        )
        .accessibilityIdentifier("rescheduleRequest.timing")
    }
}

#if DEBUG
#Preview {
    InboxPreviewHost {
        NavigationStack { RescheduleRequestView(requestID: UITestInboxFixtures.rescheduleID) }
    }
}
#endif
