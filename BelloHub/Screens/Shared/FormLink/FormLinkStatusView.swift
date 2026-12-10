//
//  FormLinkStatusView.swift
//  BelloHub
//

import SwiftUI

/// A link's status (D132; D163, F4): who and which form, its honest history as a line (made, shared, waiting or
/// answered), the message with its address, and the send button: the client's chat with the link, "Another way" for
/// the other chat app or the share sheet (D179). Copying and turning it off are in the menu.
/// Nothing says delivered or read: Bello Hub cannot know.
struct FormLinkStatusView: View {
    @Bindable var viewModel: FormSendViewModel

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(ProfileService.self) private var profile: ProfileService?
    @Environment(FormResponseService.self) private var responses: FormResponseService?
    @Environment(MailboxService.self) private var mailbox: MailboxService?

    var body: some View {
        if let link = viewModel.link {
            ScrollView {
                StaggeredStack(spacing: Spacing.lg) {
                    header(link)
                    notice(link)
                    // Not sent yet: the message is the next step. Sent: the line says what is waited for.
                    if viewModel.linkState == .created { FormLinkMessageCard(viewModel: viewModel) }
                    if viewModel.linkState == .expired { expired(link) }
                    FormLinkStepsList(viewModel: viewModel, firstName: firstName)
                    if viewModel.linkState?.isOpen == true, viewModel.linkState != .created {
                        FormLinkMessageCard(viewModel: viewModel)
                    }
                    if let footnote {
                        Text(footnote)
                            .font(Typography.footnote).foregroundStyle(Palette.ink2)
                            .accessibilityIdentifier("formLink.footnote")
                    }
                    if let message = viewModel.errorMessage {
                        StatusLine(text: Text(verbatim: message), icon: .alert, tone: .attention)
                            .accessibilityIdentifier("formLink.error")
                    }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .accessibilityIdentifier("formLink.status")
            .safeAreaInset(edge: .bottom) { if viewModel.linkState != .expired { actions } }
        } else {
            // The link was cancelled on another iPhone, or the client's data deleted.
            EmptyState(icon: .link, title: "formLink.gone.title", message: "formLink.gone.message")
                .accessibilityIdentifier("formLink.gone")
                .centeredOnScreen()
        }
    }

    // MARK: - Sections

    private func header(_ link: FormLink) -> some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
            : AnyLayout(HStackLayout(spacing: Spacing.md))
        return layout {
            PhotoAvatar(name: viewModel.client?.name ?? "", ownerID: link.clientID, size: 56)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                if let name = viewModel.client?.name { WordFitTitle(text: name) }
                Text(verbatim: FormLinkWords.title(of: link, locale: locale))
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("formLink.summary")
                Text(headerTitle(link))
                    .font(Typography.metaStrong).foregroundStyle(Palette.ink)
                    .accessibilityIdentifier("formLink.title")
                // The one shared chip (P6, D230): Waiting, To review, Kept or Expired.
                if let status = FormLinkStatusRules.status(
                    of: link, answerIsNew: answerIsNew(link), now: viewModel.currentDate
                ) {
                    FormLinkStatusChip(status: status)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// The link ran out with no answer: what happened, and the one thing left to do.
    private func expired(_ link: FormLink) -> some View {
        let day = formatters.recentDate(link.expiresAt, now: viewModel.currentDate)
        let name = firstName
        return EmptyState(
            icon: .link, title: Text("formLink.expired.title"),
            message: Text(LocalizedStringResource(
                "formLink.expired.message", defaultValue: "\(name) didn't answer by \(day)."
            ).localized(in: locale)),
            actions: [.secondary(
                Text("formLink.expired.another"), id: "formLink.sendAnotherButton", action: viewModel.chooseAnother
            )]
        )
        .accessibilityIdentifier("formLink.expired")
    }

    /// What she could not guess from the steps: an open link used again, one that still opens, an answer that won.
    @ViewBuilder
    private func notice(_ link: FormLink) -> some View {
        if viewModel.linkState == .ending {
            endingNotice
                .accessibilityIdentifier("formLink.endingNotice")
        } else if viewModel.linkState == .answered, link.cancelRequestedAt != nil {
            InlineNotice(
                style: .info, title: "formLink.raced.title", message: "formLink.raced.message", icon: .chat
            )
                .accessibilityIdentifier("formLink.racedNotice")
        } else if viewModel.reusedOpenLink, viewModel.linkState?.isOpen == true {
            InlineNotice(
                style: .info, title: "formLink.reused.title", message: "formLink.reused.message", icon: .clock
            )
                .accessibilityIdentifier("formLink.reusedNotice")
        }
    }

    /// Offline says both that there is no internet and that the link still opens; online, only what is waited for.
    /// Refused by the server, that it still opens, with Try again.
    @ViewBuilder
    private var endingNotice: some View {
        if viewModel.cancellationWasRefused {
            InlineNotice(
                style: .warning, title: Text("formLink.ending.refused.title"),
                message: Text("formLink.ending.refused.message"), icon: .alert,
                action: InlineNotice.Action(
                    title: Text("formSend.tryAgain"), identifier: "formLink.ending.retry",
                    perform: viewModel.retryCancel
                )
            )
        } else if viewModel.isOffline {
            InlineNotice(
                style: .warning, title: Text("formLink.ending.title"), message: Text("formLink.ending.offline"),
                icon: .wifiSlash
            )
        } else {
            InlineNotice(style: .warning, title: Text("formLink.ending.message"), icon: .clock)
        }
    }

    private var actions: some View {
        FloatingDock {
            VStack(spacing: Spacing.sm) {
                if viewModel.linkState?.isOpen == true {
                    ClientSendControls(
                        sender: viewModel.sender, recipient: viewModel.recipient,
                        text: viewModel.isWorking ? nil : viewModel.message?.text,
                        shareTitle: viewModel.linkState == .shared ? "formLink.shareAgain" : "formLink.share",
                        screen: "formLink", identifier: "formLink.shareButton"
                    )
                } else {
                    if viewModel.link?.answerID != nil {
                        Button { viewModel.openAnswer() } label: { Text("formLink.openAnswer") }
                            .buttonStyle(.belloPrimary)
                            .accessibilityIdentifier("formLink.openAnswerButton")
                    }
                    // An answer that came first is the one thing to see (3I); another form starts from the record.
                    if !answerCameFirst {
                        Button { viewModel.chooseAnother() } label: { Text("formLink.sendAnother") }
                            .buttonStyle(sendAnotherStyle)
                            .accessibilityIdentifier("formLink.sendAnotherButton")
                    }
                }
            }
        }
    }

    /// The one thing left to do on an ended link is the main button; beside "See answer", or while the link still
    /// opens, it is the second one.
    private var sendAnotherStyle: BelloButtonStyle {
        viewModel.linkState == .ending || viewModel.link?.answerID != nil ? .belloSecondary : .belloPrimary
    }

    // MARK: - Words

    private var firstName: String {
        BidiIsolate.wrap(viewModel.client?.firstName ?? "")
    }

    private var answerCameFirst: Bool {
        viewModel.linkState == .answered && viewModel.link?.cancelRequestedAt != nil
    }

    /// Before she sends it: how long it lasts. After: what Bello Hub does not know. Closed: nothing to add.
    private var footnote: String? {
        switch viewModel.linkState {
        case .created?:
            String(localized: LocalizedStringResource("formLink.footnote.lifetime").localized(in: locale))
        case .copied?, .shared?:
            String(localized: LocalizedStringResource("formLink.footnote.delivery").localized(in: locale))
        default:
            nil
        }
    }

    /// An answer that came while she was turning the link off says so; the rest is the state's own name.
    private func headerTitle(_ link: FormLink) -> String {
        guard answerCameFirst else {
            return viewModel.linkState?.label ?? ""
        }
        return String(localized: LocalizedStringResource("formLink.step.answered").localized(in: locale))
    }

    private var formatters: Formatters { .forms(profile: profile, locale: locale) }

    private func answerIsNew(_ link: FormLink) -> Bool? {
        FormLinkStatusRules.answerIsNew(
            link, newResponseIDs: Set(responses?.newResponses.map(\.id) ?? []),
            newHealthFormIDs: Set(mailbox?.imports.map(\.formID) ?? []),
            newConsentIDs: Set(responses?.newConsents.map(\.id) ?? [])
        )
    }
}
