//
//  MessageClientContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 3.6: her quick replies, the one she picked filled in for this visit, and the button that opens the chat.
/// She always reads the text before it opens (D14: the app never sends by itself).
struct MessageClientContentView: View {
    @State private var viewModel: MessageClientViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        appointmentID: UUID, suggested: BuiltInQuickReply? = nil, appointments: AppointmentService,
        vault: VaultService, profile: ProfileService, setup: BookingSetupService, messages: MessageService,
        links: ClientLinkService, toasts: ToastService
    ) {
        _viewModel = State(initialValue: MessageClientViewModel(
            appointmentID: appointmentID, suggested: suggested, appointments: appointments, vault: vault,
            profile: profile, setup: setup, messages: messages, links: links, toasts: toasts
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
                        Button { dismiss() } label: { Text("common.close") }
                            .accessibilityIdentifier("messageClient.closeButton")
                            .keyboardShortcut(.cancelAction)
                    }
                }
        }
        .task { await viewModel.loadAsync() }
        .presentationDetents([.large])
        .presentationBackground(Palette.bg)
    }

    private var title: Text {
        guard let client = viewModel.visit?.client else { return Text("messageClient.title.plain") }
        let name = client.name.split(separator: " ").first.map(String.init) ?? client.name
        return Text(
            spoken: LocalizedStringResource("messageClient.title", defaultValue: "Message \(name)"), locale: locale
        )
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if let visit = viewModel.visit {
            form(visit)
        } else {
            VisitStateView(
                prefix: "messageClient", isMissing: viewModel.isMissing, errorMessage: viewModel.errorMessage,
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
                    identifier: "messageClient.summary"
                )
                Text(viewModel.hasNumber ? "messageClient.subtitle" : "messageClient.subtitle.noNumber")
                    .font(Typography.body).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("messageClient.subtitle")
                replies
                preview
                outcome
                NavigationLink { QuickRepliesView() } label: {
                    Text("messageClient.editTemplates")
                        .font(Typography.metaStrong).foregroundStyle(Palette.roseText)
                        .frame(minHeight: Spacing.touchTarget, alignment: .leading)
                }
                .accessibilityIdentifier("messageClient.editTemplatesLink")
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("messageClient.form")
        .safeAreaInset(edge: .bottom) { openButton }
    }

    private var replies: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("messageClient.replies")
                .font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            ForEach(viewModel.replies) { reply in
                ChoiceCard(
                    title: reply.title, isSelected: reply.id == viewModel.selectedID,
                    identifier: "messageClient.reply.\(reply.id.uuidString)"
                ) { viewModel.select(reply) }
            }
        }
    }

    @ViewBuilder
    private var preview: some View {
        if let text = viewModel.text {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("messageClient.preview")
                    .font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                    .accessibilityAddTraits(.isHeader)
                Text(verbatim: text)
                    .font(Typography.body).foregroundStyle(Palette.sageText)
                    .padding(Spacing.md)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Palette.sageWash, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
                    .accessibilityIdentifier("messageClient.preview")
                if viewModel.lacksServiceAftercare {
                    Label { Text("messageClient.aftercare.none") } icon: { Image(icon: .info) }
                        .font(Typography.meta).foregroundStyle(Palette.ink2)
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier("messageClient.aftercareNone")
                }
                if let from = viewModel.checkInLinkFrom { checkInLater(from) }
                if viewModel.showsLinkLine { linkNote }
            }
        }
    }

    /// JOURNEY-13: before the booked end the check-in link cannot go yet; she sees when it can.
    private func checkInLater(_ from: Date) -> some View {
        let time = viewModel.business.formatters(displayLocale: locale).time(from)
        return Label {
            Text(spoken: LocalizedStringResource(
                "messageClient.aftercare.checkInLater",
                defaultValue: """
                    The check-in link can go once the visit ends, at \(time). \
                    If you send now, the message goes without it.
                    """
            ), locale: locale)
        } icon: { Image(icon: .info) }
            .font(Typography.meta).foregroundStyle(Palette.ink2)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("messageClient.checkInLater")
    }

    /// Which link the message carries, said quietly: her client's own link to change or cancel, or her booking page and
    /// why.
    @ViewBuilder
    private var linkNote: some View {
        if viewModel.isPreparingLink {
            HStack(spacing: Spacing.sm) {
                ProgressView()
                Text("messageClient.link.preparing")
            }
            .font(Typography.meta).foregroundStyle(Palette.ink2)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("messageClient.linkNote.preparing")
        } else if let choice = viewModel.linkChoice, choice.link == nil {
            // SET-08: no client link and her page is not online, so the message goes without one.
            Label { Text("messageClient.link.none") } icon: { Image(icon: .info) }
                .font(Typography.meta).foregroundStyle(Palette.ink2)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("messageClient.linkNote.none")
        } else if let choice = viewModel.linkChoice {
            Label { Text(linkNoteText(choice)) } icon: { Image(icon: choice.source == .manageLink ? .check : .link) }
                .font(Typography.meta).foregroundStyle(Palette.ink2)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("messageClient.linkNote.\(linkNoteID(choice))")
        }
    }

    private func linkNoteText(_ choice: ClientLinkChoice) -> LocalizedStringResource {
        let name = clientFirstName
        switch choice.source {
        case .manageLink:
            return LocalizedStringResource(
                "messageClient.link.manage", defaultValue: "The link lets \(name) change or cancel this visit."
            ).localized(in: locale)
        case .bookingPage(.addedByHand):
            return LocalizedStringResource("messageClient.link.addedByHand").localized(in: locale)
        case .bookingPage(.notActive):
            return LocalizedStringResource("messageClient.link.notActive").localized(in: locale)
        case .bookingPage(.offline):
            return LocalizedStringResource(
                "messageClient.link.offline",
                defaultValue: """
                You are offline, so the message has your booking link. Sending tries \(name)'s own link again.
                """
            ).localized(in: locale)
        case .bookingPage(.failed):
            return LocalizedStringResource(
                "messageClient.link.failed",
                defaultValue: "\(name)'s own link could not be prepared, so the message has your booking link."
            ).localized(in: locale)
        }
    }

    private func linkNoteID(_ choice: ClientLinkChoice) -> String {
        switch choice.source {
        case .manageLink: "manage"
        case .bookingPage(.addedByHand): "addedByHand"
        case .bookingPage(.notActive): "notActive"
        case .bookingPage(.offline): "offline"
        case .bookingPage(.failed): "failed"
        }
    }

    private var clientFirstName: String {
        let name = viewModel.visit?.client.name ?? ""
        let first = name.split(separator: " ").first.map(String.init) ?? name
        return BidiIsolate.wrap(first)
    }

    @ViewBuilder
    private var outcome: some View {
        switch viewModel.outcome {
        case .opened(let channel)?:
            Text(channel == .whatsapp ? "appointment.opened.whatsapp" : "appointment.opened.sms")
                .font(Typography.meta).foregroundStyle(Palette.sageText)
                .accessibilityIdentifier("messageClient.opened")
        case .needsShareSheet(let text)?:
            ShareFallbackCard(text: text, identifier: "messageClient.shareFallback")
        case nil:
            EmptyView()
        }
    }

    private var openButton: some View {
        Button { viewModel.open() } label: {
            if viewModel.isWorking {
                ProgressView()
            } else {
                Text(viewModel.hasNumber ? "messageClient.open" : "messageClient.share")
            }
        }
        .buttonStyle(.belloPrimary)
        .disabled(viewModel.selectedReply == nil || viewModel.isWorking || viewModel.isPreparingLink)
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
        .accessibilityIdentifier("messageClient.openButton")
    }
}
