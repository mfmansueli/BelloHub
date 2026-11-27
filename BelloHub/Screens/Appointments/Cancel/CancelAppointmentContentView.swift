//
//  CancelAppointmentContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 3.5: who is cancelling, what it means for the client under her rules, the message to her, and the
/// confirmation, with her private reason and "Reschedule instead". After it is saved the sheet says so, how the chat
/// was opened, and offers the freed time to the people waiting for that day (WORK-09).
struct CancelAppointmentContentView: View {
    @State private var viewModel: CancelAppointmentViewModel
    private let onReschedule: (() -> Void)?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        appointmentID: UUID, appointments: AppointmentService, vault: VaultService, profile: ProfileService,
        setup: BookingSetupService, messages: MessageService, sync: BookingSyncService? = nil,
        onReschedule: (() -> Void)? = nil
    ) {
        _viewModel = State(initialValue: CancelAppointmentViewModel(
            appointmentID: appointmentID, appointments: appointments, vault: vault, profile: profile, setup: setup,
            messages: messages, sync: sync
        ))
        self.onReschedule = onReschedule
    }

    var body: some View {
        NavigationStack {
            content
                .background(Palette.bg)
                .navigationTitle(Text("cancelAppointment.title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button { dismiss() } label: { Text("common.close") }
                            .accessibilityIdentifier("cancelAppointment.closeButton")
                            .keyboardShortcut(.cancelAction)
                    }
                }
        }
        .task { await viewModel.loadAsync() }
        .presentationDetents([.large])
        .presentationBackground(Palette.bg)
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if let done = viewModel.done {
            finished(done)
        } else if let visit = viewModel.visit {
            form(visit)
        } else {
            VisitStateView(
                prefix: "cancelAppointment", isMissing: viewModel.isMissing, errorMessage: viewModel.errorMessage,
                retry: viewModel.load
            )
        }
    }

    // MARK: - Form

    private func form(_ visit: VisitContext) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                VisitSummaryRow(
                    visit: visit, formatters: viewModel.business.formatters(displayLocale: locale), now: Date(),
                    identifier: "cancelAppointment.summary"
                )
                if viewModel.canCancel {
                    if let message = viewModel.actionErrorMessage {
                        ErrorNotice(
                            message: message, actionTitle: "appointment.error.dismiss",
                            action: viewModel.dismissActionError
                        )
                            .accessibilityIdentifier("cancelAppointment.saveError")
                    }
                    who(visit)
                    notice(visit)
                    reasonField
                    if viewModel.offersMessage { messageCard(visit) }
                } else {
                    InlineNotice(style: .info, title: "cancelAppointment.closed")
                        .accessibilityIdentifier("cancelAppointment.closed")
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("cancelAppointment.form")
        .safeAreaInset(edge: .bottom) { if viewModel.canCancel { buttons } }
    }

    private func who(_ visit: VisitContext) -> some View {
        let name = firstName(visit.client)
        let clientTitle = LocalizedStringResource("cancelAppointment.who.client", defaultValue: "\(name) is canceling")
            .resolved(in: locale)
        let clientDetail = LocalizedStringResource("cancelAppointment.who.client.detail").resolved(in: locale)
        return VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("cancelAppointment.who")
                .font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            ChoiceCard(
                title: LocalizedStringResource("cancelAppointment.who.me").resolved(in: locale),
                subtitle: LocalizedStringResource("cancelAppointment.who.me.detail").resolved(in: locale),
                isSelected: viewModel.cancelledBy == .professional, identifier: "cancelAppointment.who.professional"
            ) { viewModel.cancelledBy = .professional }
            ChoiceCard(
                title: clientTitle, subtitle: clientDetail,
                isSelected: viewModel.cancelledBy == .client, identifier: "cancelAppointment.who.client"
            ) { viewModel.cancelledBy = .client }
            // The name keeps its isolates on screen (right-to-left order); VoiceOver and braille read it without them.
            .accessibilityLabel(Text(verbatim: SpokenLabel.join([clientTitle, clientDetail], locale: locale)))
        }
    }

    @ViewBuilder
    private func notice(_ visit: VisitContext) -> some View {
        let name = firstName(visit.client)
        let formatters = viewModel.business.formatters(displayLocale: locale)
        switch viewModel.notice {
        case .byProfessional:
            InlineNotice(style: .info, title: Text(spoken: LocalizedStringResource(
                "cancelAppointment.notice.professional",
                defaultValue: "Canceled by you, so it does not count against \(name)."
            ), locale: locale))
            .accessibilityIdentifier("cancelAppointment.notice")
        case .clientInTime(let hours):
            let window = formatters.hours(hours)
            InlineNotice(style: .info, title: Text(spoken: LocalizedStringResource(
                "cancelAppointment.notice.inTime",
                defaultValue: "\(name) is canceling in time (free up to \(window) before). Nothing is noted."
            ), locale: locale))
            .accessibilityIdentifier("cancelAppointment.notice")
        case .clientLate(let hours, let counts):
            InlineNotice(
                style: .warning,
                title: lateText(window: formatters.hours(hours), counts: counts, name: name)
            )
            .accessibilityIdentifier("cancelAppointment.notice")
        case nil:
            EmptyView()
        }
    }

    private func lateText(window: String, counts: Bool, name: String) -> Text {
        if counts {
            return Text(spoken: LocalizedStringResource(
                "cancelAppointment.notice.lateCounts",
                defaultValue: """
                This is less than \(window) before the visit. It is saved as a late cancellation and counts \
                toward \(name)'s limit.
                """
            ), locale: locale)
        }
        return Text(spoken: LocalizedStringResource(
            "cancelAppointment.notice.late",
            defaultValue: """
            This is less than \(window) before the visit. It is saved as a late cancellation, and your rule \
            does not count it toward \(name)'s limit.
            """
        ), locale: locale)
    }

    private func messageCard(_ visit: VisitContext) -> some View {
        let name = firstName(visit.client)
        return VStack(alignment: .leading, spacing: Spacing.sm) {
            Toggle(isOn: $viewModel.sendsMessage) {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(spoken: LocalizedStringResource(
                        "messageClient.title", defaultValue: "Message \(name)"
                    ), locale: locale)
                        .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    Text("cancelAppointment.message.detail").font(Typography.meta).foregroundStyle(Palette.ink2)
                }
            }
            .tint(Palette.sage)
            .frame(minHeight: Spacing.touchTarget)
            .accessibilityIdentifier("cancelAppointment.messageToggle")
            if viewModel.sendsMessage, let preview = viewModel.messagePreview {
                Text(spoken: preview, locale: locale)
                    .font(Typography.meta).foregroundStyle(Palette.sageText)
                    .padding(Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.sageWash, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
                    .accessibilityIdentifier("cancelAppointment.messagePreview")
            }
        }
        .padding(Spacing.md)
        .belloCard(cornerRadius: Radius.tile)
    }

    private var reasonField: some View {
        BelloTextField(
            title: "cancelAppointment.reason.title", text: $viewModel.reason,
            prompt: "cancelAppointment.reason.prompt", isSensitive: true, identifier: "cancelAppointment.reasonField"
        )
    }

    private var buttons: some View {
        VStack(spacing: Spacing.sm) {
            Button { viewModel.confirm() } label: {
                if viewModel.isWorking { ProgressView() } else { Text("cancelAppointment.confirm") }
            }
            .buttonStyle(.belloPrimary)
            .disabled(viewModel.isWorking)
            .accessibilityIdentifier("cancelAppointment.confirmButton")
            if let onReschedule {
                // A client who asks to move often lands here first: the move keeps her visit (WORK-09).
                Button(action: onReschedule) { Text("cancelAppointment.rescheduleInstead") }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("cancelAppointment.rescheduleInsteadButton")
            }
            Button { dismiss() } label: { Text("cancelAppointment.keep") }
                .buttonStyle(.belloTertiary)
                .accessibilityIdentifier("cancelAppointment.keepButton")
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
    }

    // MARK: - Done

    private func finished(_ done: CancelAppointmentViewModel.Done) -> some View {
        ScrollView {
            VStack(spacing: Spacing.lg) {
                SuccessSeal().padding(.top, Spacing.xl).announcesScreen("cancelAppointment.done.title")
                Text("cancelAppointment.done.title")
                    .font(Typography.title).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("cancelAppointment.done.title")
                if let message = done.message { messageOutcome(message) }
                if let freed = done.freed { waitlistLink(freed, waiting: done.waiting) }
                Button { dismiss() } label: { Text("appointment.done") }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("cancelAppointment.doneButton")
            }
            .padding(.horizontal, Spacing.gutter)
        }
        .accessibilityIdentifier("cancelAppointment.done")
    }

    /// The freed time goes to the people waiting for that day; the waitlist screen holds it for whoever she picks.
    private func waitlistLink(_ freed: WaitlistBoard.OpenTime, waiting: Int) -> some View {
        NavigationLink { WaitlistView(freed: freed) } label: {
            Text(spoken: LocalizedStringResource(
                "cancelAppointment.done.waitlist", defaultValue: "Offer this time to \(waiting) people waiting"
            ), locale: locale)
        }
        .buttonStyle(.belloSecondary)
        .accessibilityIdentifier("cancelAppointment.done.waitlistButton")
    }

    @ViewBuilder
    private func messageOutcome(_ outcome: MessageService.Outcome) -> some View {
        switch outcome {
        case .opened(let channel):
            Text(channel == .whatsapp ? "appointment.opened.whatsapp" : "appointment.opened.sms")
                .font(Typography.meta).foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("cancelAppointment.opened")
        case .needsShareSheet(let text):
            ShareFallbackCard(text: text, identifier: "cancelAppointment.shareFallback")
        }
    }

    private func firstName(_ client: Client) -> String {
        client.name.split(separator: " ").first.map(String.init) ?? client.name
    }
}
