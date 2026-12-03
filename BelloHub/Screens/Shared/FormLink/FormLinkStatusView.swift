//
//  FormLinkStatusView.swift
//  BelloHub
//

import SwiftUI

/// A link's status (D132, prototype `linkCreated`, `linkShared`): the form, the version and the client, the state,
/// the address with Copy, its honest history (made, shared, waiting or answered), and Share / Share again. Cancel
/// stops the link. Nothing says delivered or read: Bello Hub cannot know.
struct FormLinkStatusView: View {
    @Bindable var viewModel: FormSendViewModel

    @Environment(\.locale) private var locale
    @State private var confirmsCancel = false

    var body: some View {
        if let link = viewModel.link {
            ScrollView {
                StaggeredStack(spacing: Spacing.lg) {
                    header(link)
                    notice(link)
                    if viewModel.linkState?.isOpen == true { addressCard }
                    FormLinkStepsList(viewModel: viewModel, firstName: firstName)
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
            .safeAreaInset(edge: .bottom) { actions.motionBar() }
        } else {
            // The link was cancelled on another iPhone, or the client's data deleted.
            EmptyState(icon: .link, title: "formLink.gone.title", message: "formLink.gone.message")
                .accessibilityIdentifier("formLink.gone")
                .centeredOnScreen()
        }
    }

    // MARK: - Sections

    private func header(_ link: FormLink) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(headerTitle(link))
                .font(Typography.title).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("formLink.title")
            Text(summary(link))
                .font(Typography.meta).foregroundStyle(Palette.ink2)
                .accessibilityIdentifier("formLink.summary")
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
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

    /// What she sends: the sentence that tells the client what it is, the address in full, and Copy for both.
    private var addressCard: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if let message = viewModel.message {
                Text(verbatim: message.sentence)
                    .font(Typography.callout)
                    .foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
                    .accessibilityIdentifier("formLink.message")
            }
            addressRow
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        // .contain keeps Copy its own identifier: on a plain container the card's id would replace it.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("formLink.addressCard")
    }

    /// The address, or a quiet placeholder while the server answers.
    private var addressRow: some View {
        HStack(spacing: Spacing.row) {
            Group {
                if let address = viewModel.address {
                    // As she would read it aloud, with no "https://" (1T); Copy takes the whole address.
                    Text(verbatim: Self.shown(address.url))
                        .font(Typography.callout)
                        .foregroundStyle(Palette.ink2)
                        .textSelection(.enabled)
                        .environment(\.layoutDirection, .leftToRight)
                        .accessibilityIdentifier("formLink.address")
                } else if viewModel.isLoadingAddress {
                    ProgressView().accessibilityLabel(Text("formLink.address.loading"))
                } else {
                    Button { viewModel.loadAddress() } label: { Text("formLink.address.retry") }
                        .buttonStyle(.belloLink)
                        .accessibilityIdentifier("formLink.address.retry")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button { viewModel.copy() } label: { Text("formLink.copy") }
                .buttonStyle(.belloLink)
                .disabled(viewModel.message == nil)
                .accessibilityLabel(Text("formLink.copy.label"))
                .accessibilityIdentifier("formLink.copyButton")
        }
    }

    @ViewBuilder
    private var actions: some View {
        VStack(spacing: Spacing.sm) {
            if viewModel.linkState?.isOpen == true {
                Button { viewModel.share() } label: {
                    Label {
                        Text(viewModel.linkState == .shared ? "formLink.shareAgain" : "formLink.share")
                            .fixedSize(horizontal: false, vertical: true)
                    } icon: { Image(icon: .share) }
                }
                .buttonStyle(.belloPrimary)
                .disabled(viewModel.message == nil)
                .accessibilityIdentifier("formLink.shareButton")
                Button(role: .destructive) { confirmsCancel = true } label: { Text("formLink.cancel") }
                    .buttonStyle(.belloTertiary)
                    .buttonLoading(viewModel.isWorking)
                    .accessibilityIdentifier("formLink.cancelButton")
                    .anchoredConfirmation(Text("formLink.cancel.confirmTitle"), isPresented: $confirmsCancel) {
                        Button(role: .destructive) {
                            viewModel.cancelLink()
                        } label: { Text("formLink.cancel.confirm") }
                            .accessibilityIdentifier("formLink.cancelConfirmButton")
                        Button(role: .cancel) {} label: { Text("formLink.cancel.keep") }
                    } message: {
                        Text(cancelMessage)
                    }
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
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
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

    private func summary(_ link: FormLink) -> String {
        let name = BidiIsolate.wrap(viewModel.client?.name ?? "")
        let form = FormLinkWords.title(of: link, locale: locale)
        guard viewModel.linkState?.isClosed != true else { return form + " · " + name }
        return String(localized: LocalizedStringResource(
            "formLink.summary", defaultValue: "\(form) · for \(name)"
        ).localized(in: locale))
    }

    private static func shown(_ url: URL) -> String {
        (url.host() ?? "") + url.path()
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

    private var cancelMessage: String {
        String(localized: LocalizedStringResource(
            "formLink.cancel.confirmMessage", defaultValue: "\(firstName) can no longer answer with it."
        ).localized(in: locale))
    }
}
