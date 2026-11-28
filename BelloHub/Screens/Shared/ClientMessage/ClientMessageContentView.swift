//
//  ClientMessageContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of the client message sheet: who it goes to, the text ready to read and edit, and the button that opens
/// the chat. She always reads it before it opens (D14: the app never sends by itself).
struct ClientMessageContentView: View {
    @State private var viewModel: ClientMessageViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(ToastService.self) private var toasts: ToastService?
    /// "Start the count again" asks first, as in No-show history.
    @State private var confirmsLift = false

    init(
        request: ClientMessageRequest, appointments: AppointmentService, vault: VaultService, profile: ProfileService,
        setup: BookingSetupService, messages: MessageService, links: ClientLinkService? = nil,
        onlineBooking: (any OnlineBookingSwitching)? = nil
    ) {
        _viewModel = State(initialValue: ClientMessageViewModel(
            request: request, appointments: appointments, vault: vault, profile: profile, setup: setup,
            messages: messages, links: links, onlineBooking: onlineBooking
        ))
    }

    var body: some View {
        NavigationStack {
            content
                .background(Palette.bg)
                .navigationTitle(title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .close) { dismiss() }
                            .accessibilityIdentifier("clientMessage.closeButton")
                            .keyboardShortcut(.cancelAction)
                    }
                }
        }
        .task { await viewModel.loadAsync() }
        // The sheet shows "WhatsApp is open" in place; VoiceOver hears it too, with the success haptic (C20).
        .onChange(of: viewModel.outcome) { _, outcome in
            guard case .opened(let channel)? = outcome else { return }
            let opened: LocalizedStringResource = channel == .whatsapp
                ? "appointment.opened.whatsapp" : "appointment.opened.sms"
            toasts?.announce(String(localized: opened.localized(in: locale)), haptic: true)
        }
        .presentationDetents([.large])
        .presentationBackground(Palette.bg)
    }

    private var title: Text {
        guard let client = viewModel.client else { return Text("messageClient.title.plain") }
        let name = client.firstName
        return Text(
            spoken: LocalizedStringResource("messageClient.title", defaultValue: "Message \(name)"), locale: locale
        )
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if let client = viewModel.client {
            form(client)
        } else if viewModel.isMissing {
            EmptyState(
                icon: .user, title: Text("clientMessage.missing.title"), message: Text("clientMessage.missing.message")
            )
            .accessibilityIdentifier("clientMessage.missing")
            .frame(maxHeight: .infinity)
        } else if let message = viewModel.errorMessage {
            EmptyState(
                icon: .alert, title: Text("appointment.error.title"), message: Text(verbatim: message),
                actionTitle: "appointment.error.retry", action: viewModel.load
            )
            .accessibilityIdentifier("clientMessage.error")
            .frame(maxHeight: .infinity)
        } else {
            ListLoadingView(rows: 3)
                .padding(Spacing.gutter)
                .frame(maxHeight: .infinity, alignment: .top)
                .accessibilityIdentifier("clientMessage.loading")
        }
    }

    // MARK: - Form

    private func form(_ client: Client) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                HStack(spacing: Spacing.row) {
                    Avatar(name: client.name, id: client.id.uuidString, size: 52)
                    Text(verbatim: client.name)
                        .font(Typography.subtitle).foregroundStyle(Palette.ink)
                    Spacer(minLength: 0)
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("clientMessage.summary")
                if viewModel.hasNoFormLink {
                    noFormLink
                } else {
                    Text(viewModel.hasNumber ? "clientMessage.subtitle" : "clientMessage.subtitle.noNumber")
                        .font(Typography.body).foregroundStyle(Palette.ink2)
                        .accessibilityIdentifier("clientMessage.subtitle")
                    if viewModel.showsPause, let pause = viewModel.pause { pauseNotice(pause, client: client) }
                    if !viewModel.replies.isEmpty { replies }
                    BelloNoteField(
                        title: Text("clientMessage.draft.label"), text: $viewModel.draft,
                        identifier: "clientMessage.draft"
                    )
                    outcome
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("clientMessage.form")
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            if !viewModel.hasNoFormLink { openButton }
        }
    }

    /// Her quick replies that need no visit, as chips: one tap puts the reply, filled in, in the text (CLI-21).
    private var replies: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("clientMessage.replies.title")
                .font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
                ForEach(viewModel.replies) { reply in
                    Button { viewModel.select(reply) } label: { Text(verbatim: reply.title) }
                        .buttonStyle(.belloChip(selected: reply.id == viewModel.selectedReplyID))
                        .accessibilityAddTraits(reply.id == viewModel.selectedReplyID ? .isSelected : [])
                        .accessibilityIdentifier("clientMessage.reply.\(reply.id.uuidString)")
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientMessage.replies")
    }

    /// JOURNEY-08: the client cannot book online now, so the text goes without her booking page; one tap starts the
    /// count again (or turns online booking back on) and the link comes back.
    private func pauseNotice(_ pause: OnlineBookingPause, client: Client) -> some View {
        let name = BidiIsolate.wrap(client.firstName)
        let title = LocalizedStringResource(
            "clientMessage.paused.title", defaultValue: "\(name) cannot book online right now"
        ).localized(in: locale)
        let message: LocalizedStringResource = switch pause {
        case .stopped: "clientMessage.paused.stopped"
        case .noShowLimit: "clientMessage.paused.noShows"
        }
        return VStack(alignment: .leading, spacing: Spacing.sm) {
            InlineNotice(style: .info, title: Text(title), message: Text(message))
            Button { confirmsLift = true } label: {
                Text(pause == .noShowLimit ? "noShowHistory.reset.button" : "noShowHistory.reset.title")
            }
            .buttonStyle(.belloSecondary)
            .disabled(viewModel.isWorking)
            .accessibilityIdentifier("clientMessage.paused.liftButton")
            .confirmationDialog(
                Text("noShowHistory.reset.confirmTitle"), isPresented: $confirmsLift, titleVisibility: .visible
            ) {
                Button { viewModel.liftPause() } label: { Text("noShowHistory.reset.confirm") }
                    .accessibilityIdentifier("clientMessage.paused.liftConfirmButton")
                Button(role: .cancel) {} label: { Text("common.cancel") }
            } message: {
                Text("noShowHistory.reset.confirmMessage")
            }
            if let error = viewModel.resetErrorMessage {
                Text(verbatim: error).font(Typography.meta).foregroundStyle(Palette.coralText)
                    .accessibilityIdentifier("clientMessage.paused.error")
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientMessage.paused")
    }

    /// No link of the client's own can carry the form (D62-6): never her booking page instead. The next step is the
    /// paper form at the visit, kept in Health and consents (D60).
    private var noFormLink: some View {
        InlineNotice(style: .info, title: "clientMessage.healthForm.noLink.title",
                     message: "clientMessage.healthForm.noLink.message")
            .accessibilityIdentifier("clientMessage.healthForm.noLink")
    }

    @ViewBuilder
    private var outcome: some View {
        switch viewModel.outcome {
        case .opened(let channel)?:
            HStack(spacing: Spacing.sm) {
                InlineCheck()
                Text(channel == .whatsapp ? "appointment.opened.whatsapp" : "appointment.opened.sms")
                    .font(Typography.meta).foregroundStyle(Palette.sageText)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("clientMessage.opened")
        case .needsShareSheet(let text)?:
            ShareFallbackCard(text: text, identifier: "clientMessage.shareFallback")
        case nil:
            EmptyView()
        }
    }

    private var openButton: some View {
        Button { viewModel.open() } label: {
            Text(viewModel.hasNumber ? "messageClient.open" : "messageClient.share")
        }
        .buttonStyle(.belloPrimary)
        .buttonLoading(viewModel.isWorking)
        // canOpen is false while working too; the loading button keeps its color instead of greying out.
        .disabled(!viewModel.canOpen && !viewModel.isWorking)
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
        .accessibilityIdentifier("clientMessage.openButton")
    }
}
