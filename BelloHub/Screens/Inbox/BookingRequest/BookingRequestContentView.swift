//
//  BookingRequestContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 2.10: who asks, for what and when, why it waits for her (`BookingRequestReason`), the "start the count
/// from zero" switch for the no-show limit, and Decline / Approve. Approving a new client the free registrations no
/// longer cover opens the paywall, and the approval goes out by itself once a plan is active (D61).
/// A request made without the e-mail code ("Confirm on WhatsApp") shows the "Not verified" badge with its reference.
struct BookingRequestContentView: View {
    @State private var viewModel: BookingRequestViewModel
    @State private var agendaSheet: AgendaSheet?
    let settings: CalendarSettings
    @Environment(\.locale) private var locale

    init(viewModel: BookingRequestViewModel, settings: CalendarSettings) {
        _viewModel = State(initialValue: viewModel)
        self.settings = settings
    }

    private var formatters: Formatters { settings.formatters(locale: locale) }

    var body: some View {
        content
            .background(Palette.bg)
            .navigationTitle(Text("bookingRequest.title"))
            .navigationBarTitleDisplayMode(.inline)
            .refreshable { await viewModel.refreshAsync() }
            // TS-04: the outcome notice shows the answer; VoiceOver hears it once it reached the server.
            .onChange(of: viewModel.phase) { old, new in viewModel.phaseChanged(from: old, to: new) }
            .task { await viewModel.loadAsync() }
            .sheet(isPresented: $viewModel.isPaywallPresented, onDismiss: viewModel.paywallClosed) { PaywallSheet() }
            .onChange(of: viewModel.hasActivePlan) { viewModel.planChanged() }
            .agendaSheet(item: $agendaSheet)
            .sheet(isPresented: $viewModel.isSuggestSheetPresented) {
                SuggestTimeSheet(
                    viewModel: viewModel, clientName: viewModel.booking?.client.name ?? "",
                    timeZone: settings.timeZone
                )
            }
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .loading:
            ScrollView { ListLoadingView(rows: 2).padding(Spacing.gutter) }
                .accessibilityIdentifier("bookingRequest.loading")
        case .missing:
            ScrollView {
                EmptyState(icon: .bell, title: "inbox.missing.title", message: "inbox.missing.message")
                    .padding(Spacing.gutter)
                    .accessibilityIdentifier("bookingRequest.missing")
            }
        default:
            if let booking = viewModel.booking { request(booking) }
        }
    }

    private func request(_ booking: IncomingBooking) -> some View {
        let name = BidiIsolate.wrap(booking.client.name)
        return ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                Text(spoken: LocalizedStringResource(
                    "bookingRequest.subtitle",
                    defaultValue: "\(name) asked for this time. Nothing is booked until you say yes."
                ), locale: locale)
                .font(Typography.body).foregroundStyle(Palette.ink2)
                RequestSummaryCard(
                    clientName: booking.client.name,
                    serviceLine: "\(booking.serviceName) · \(formatters.minutes(booking.totalMinutes))",
                    note: booking.note, identifier: "bookingRequest"
                ) {
                    timeLine(booking)
                    if viewModel.cancelsOften { CancelsOftenBadge(identifier: "bookingRequest.cancelsOften") }
                }
                if let message = viewModel.errorMessage, viewModel.phase.canAnswer {
                    ErrorNotice(message: message).accessibilityIdentifier("bookingRequest.error")
                }
                if viewModel.phase.canAnswer, let badge = viewModel.unverifiedBadge { unverified(badge) }
                if viewModel.phase.canAnswer, viewModel.showsReason { reason(name: name) }
                if viewModel.phase.canAnswer, viewModel.offersCountReset { resetCount }
                if viewModel.phase.canAnswer {
                    Button(action: viewModel.beginSuggestion) { Text("bookingRequest.suggest.title") }
                        .buttonStyle(.belloTertiary)
                        .accessibilityIdentifier("bookingRequest.suggestButton")
                }
                RequestOutcomeNotice(
                    phase: viewModel.phase, acceptedText: "bookingRequest.approved",
                    declinedText: "bookingRequest.declined", isWaitingForNetwork: viewModel.isWaitingForNetwork,
                    identifier: "bookingRequest.outcome"
                )
                heldSuggestion(clientName: booking.client.name)
                // HOME-04: the screen never ends on a sentence.
                RequestNextStepsRow(
                    steps: viewModel.nextSteps, firstName: viewModel.clientFirstName, agendaSheet: $agendaSheet
                )
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.bottom, Spacing.lg)
        }
        .safeAreaInset(edge: .bottom) { answerBar }
    }

    /// Approve and Decline while the request can be answered. The question goes on the bar's Decline button, so it
    /// opens from Decline, not from the whole bar.
    @ViewBuilder
    private var answerBar: some View {
        if viewModel.phase.canAnswer {
            RequestAnswerBar(
                primaryTitle: Text("bookingRequest.approve"), identifierPrefix: "bookingRequest",
                onDecline: viewModel.askToDecline, onAccept: viewModel.approve,
                declineTitle: Text(declineTitle), confirmsDecline: $viewModel.confirmsDecline
            ) {
                Button(role: .destructive, action: viewModel.decline) { Text("inbox.decline") }
                    .accessibilityIdentifier("bookingRequest.declineConfirmButton")
                Button(action: viewModel.suggestInsteadOfDeclining) { Text("bookingRequest.decline.suggestInstead") }
                    .accessibilityIdentifier("bookingRequest.declineSuggestButton")
                Button(role: .cancel) {} label: { Text("common.cancel") }
            } declineMessage: {
                Text(declineMessage)
            }
        }
    }

    // MARK: - Suggested time in flight (HOME-05)

    /// The time she suggested is still held: what and until when, and the link to send again.
    @ViewBuilder
    private func heldSuggestion(clientName: String) -> some View {
        if viewModel.phase == .declined, let held = viewModel.heldSuggestion, let url = viewModel.suggestionURL {
            heldSuggestion(held, url: url, clientName: clientName)
        }
    }

    private func heldSuggestion(_ held: HeldOffer, url: URL, clientName: String) -> some View {
        let when = "\(formatters.weekdayDayMonth(held.startsAt)), \(formatters.time(held.startsAt))"
        let name = BidiIsolate.wrap(viewModel.clientFirstName)
        let until = BidiIsolate.wrapLeftToRight(formatters.time(held.expiresAt))
        return VStack(alignment: .leading, spacing: Spacing.sm) {
            InlineNotice(
                style: .info,
                title: Text(spoken: LocalizedStringResource(
                    "bookingRequest.suggest.inFlight.title", defaultValue: "Time suggested: \(when)"
                ), locale: locale),
                message: Text(spoken: LocalizedStringResource(
                    "bookingRequest.suggest.inFlight.message",
                    defaultValue: "Held for \(name) until \(until). Send the link again if they did not get it."
                ), locale: locale)
            )
            .accessibilityIdentifier("bookingRequest.suggest.inFlight")
            SuggestionShareButton(
                url: url, clientName: clientName, title: "bookingRequest.suggest.sendAgain",
                identifier: "bookingRequest.suggest.sendAgainButton"
            )
        }
    }

    // MARK: - Decline confirmation

    private var declineTitle: LocalizedStringResource {
        let name = BidiIsolate.wrap(viewModel.clientFirstName)
        return LocalizedStringResource(
            "bookingRequest.decline.confirmTitle", defaultValue: "Decline \(name)'s request?"
        ).localized(in: locale)
    }

    private var declineMessage: LocalizedStringResource {
        let name = BidiIsolate.wrap(viewModel.clientFirstName)
        return LocalizedStringResource(
            "bookingRequest.decline.confirmMessage",
            defaultValue: "Nothing is booked. If \(name) gave an email, we send them a link to choose another time."
        ).localized(in: locale)
    }

    private func timeLine(_ booking: IncomingBooking) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.row) {
            Image(icon: .calendar).foregroundStyle(Palette.ink2).accessibilityHidden(true)
            Text(spoken: LocalizedStringResource(
                "inbox.timeRange",
                defaultValue: """
                \(formatters.weekdayDayMonth(booking.startsAt)) · \
                \(BidiIsolate.wrapLeftToRight(formatters.time(booking.startsAt))) to \
                \(BidiIsolate.wrapLeftToRight(formatters.time(booking.endsAt)))
                """
            ), locale: locale)
            .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("bookingRequest.time")
    }

    // MARK: - Sections

    @ViewBuilder
    private func reason(name: String) -> some View {
        switch viewModel.reason {
        case .noShowLimit:
            VStack(alignment: .leading, spacing: Spacing.sm) {
                InlineNotice(
                    style: .safety,
                    title: Text(spoken: LocalizedStringResource(
                        "bookingRequest.reason.noShowLimit.title",
                        defaultValue: "You asked to confirm \(name)'s bookings."
                    ), locale: locale),
                    message: Text("bookingRequest.reason.noShowLimit.message")
                )
                .accessibilityIdentifier("bookingRequest.reason")
                if let clientID = viewModel.historyClientID {
                    NavigationLink(value: AgendaRoute.noShowHistory(clientID: clientID)) {
                        Text("bookingRequest.history")
                    }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("bookingRequest.historyButton")
                }
            }
        case .planNeeded:
            // Says what Approve does now: it opens the plan, and the approval follows once she has it.
            InlineNotice(
                style: .warning, title: Text("bookingRequest.reason.planNeeded.title"),
                message: Text(spoken: LocalizedStringResource(
                    "bookingRequest.reason.planNeeded.message",
                    defaultValue: """
                    With Bello Hub Pro you can accept \(name) and every new client. Approve opens the plan; once you \
                    subscribe, it's approved.
                    """
                ), locale: locale)
            )
            .accessibilityIdentifier("bookingRequest.reason.planNeeded")
        case .heldForPlan:
            InlineNotice(
                style: .info, title: "bookingRequest.reason.heldForPlan.title",
                message: "bookingRequest.reason.heldForPlan.message"
            )
            .accessibilityIdentifier("bookingRequest.reason")
        case .newClient:
            InlineNotice(
                style: .info, title: "bookingRequest.reason.newClient.title",
                message: "bookingRequest.reason.newClient.message"
            )
            .accessibilityIdentifier("bookingRequest.reason")
        }
    }

    /// Coral like a safety notice: she should look at the WhatsApp message before saying yes.
    private func unverified(_ badge: UnverifiedRequestBadge) -> some View {
        let phone = BidiIsolate.wrapLeftToRight(badge.phone)
        let message: Text = if let reference = badge.reference.map(BidiIsolate.wrapLeftToRight) {
            Text(spoken: LocalizedStringResource(
                "bookingRequest.unverified.message",
                defaultValue: """
                The client didn't get the code. Check that the WhatsApp came from \(phone) with the reference \
                \(reference).
                """
            ), locale: locale)
        } else {
            Text(spoken: LocalizedStringResource(
                "bookingRequest.unverified.messageNoReference",
                defaultValue: """
                The client didn't get the code. Check that the WhatsApp came from \(phone).
                """
            ), locale: locale)
        }
        return VStack(alignment: .leading, spacing: Spacing.sm) {
            InlineNotice(style: .safety, title: Text("bookingRequest.unverified.title"), message: message)
                .accessibilityIdentifier("bookingRequest.unverified")
            if let releasedAt = badge.releasedAt {
                Text(spoken: LocalizedStringResource(
                    "bookingRequest.unverified.releases",
                    defaultValue: "If you do not answer, the time opens up again on \(formatters.dateTime(releasedAt))."
                ), locale: locale)
                .font(Typography.meta).foregroundStyle(Palette.ink2)
                .accessibilityIdentifier("bookingRequest.unverified.releases")
            }
        }
    }

    private var resetCount: some View {
        ToggleRow(
            title: LocalizedStringResource("bookingRequest.resetCount.title").resolved(in: locale),
            subtitle: LocalizedStringResource("bookingRequest.resetCount.detail").resolved(in: locale),
            isOn: $viewModel.resetsCount, identifier: "bookingRequest.resetCountToggle"
        )
        .padding(Spacing.md)
        .belloCard(cornerRadius: Radius.tile)
    }
}

#if DEBUG
#Preview {
    InboxPreviewHost { NavigationStack { BookingRequestView(bookingID: UITestInboxFixtures.requestID) } }
}
#endif
