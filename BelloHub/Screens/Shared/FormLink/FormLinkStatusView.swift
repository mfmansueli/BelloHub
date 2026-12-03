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
    @Environment(ProfileService.self) private var profile: ProfileService?
    @State private var confirmsCancel = false

    var body: some View {
        if let link = viewModel.link {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    header(link)
                    notice(link)
                    if viewModel.linkState?.isOpen == true { addressCard }
                    steps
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
            .safeAreaInset(edge: .bottom) { actions }
        } else {
            // The link was cancelled on another iPhone, or the client's data deleted.
            EmptyState(icon: .link, title: "formLink.gone.title", message: "formLink.gone.message")
                .accessibilityIdentifier("formLink.gone")
                .centeredOnScreen()
        }
    }

    // MARK: - Sections

    private func header(_ link: FormLink) -> some View {
        VStack(spacing: Spacing.sm) {
            IconTile(icon: headerIcon, tint: .sage)
            Text(headerTitle(link))
                .font(Typography.title).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("formLink.title")
            Text(summary(link))
                .font(Typography.meta).foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("formLink.summary")
        }
        .frame(maxWidth: .infinity)
    }

    /// What she could not guess from the steps: an open link used again, one that still opens, an answer that won.
    @ViewBuilder
    private func notice(_ link: FormLink) -> some View {
        if viewModel.linkState == .ending {
            InlineNotice(
                style: .warning,
                title: Text(viewModel.isOffline ? "formLink.ending.offline" : "formLink.ending.title"),
                message: Text("formLink.ending.message")
            )
            .accessibilityIdentifier("formLink.endingNotice")
        } else if viewModel.linkState == .answered, link.cancelRequestedAt != nil {
            InlineNotice(style: .info, title: "formLink.raced.title", message: "formLink.raced.message")
                .accessibilityIdentifier("formLink.racedNotice")
        } else if viewModel.reusedOpenLink, viewModel.linkState?.isOpen == true {
            InlineNotice(style: .info, title: "formLink.reused.title", message: "formLink.reused.message")
                .accessibilityIdentifier("formLink.reusedNotice")
        }
    }

    /// The address in full (it is what she sends) and Copy. While the server answers, a quiet placeholder.
    private var addressCard: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack(spacing: Spacing.row) {
                Group {
                    if let address = viewModel.address {
                        Text(verbatim: address.url.absoluteString)
                            .font(Typography.callout)
                            .monospaced()
                            .foregroundStyle(Palette.ink)
                            .textSelection(.enabled)
                            .environment(\.layoutDirection, .leftToRight)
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
                    .disabled(viewModel.address == nil)
                    .accessibilityIdentifier("formLink.copyButton")
            }
            .padding(Spacing.md)
            .belloCard()
            // .contain keeps Copy its own identifier: on a plain container the card's id would replace it.
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("formLink.address")
            Text(individualNote)
                .font(Typography.footnote).foregroundStyle(Palette.ink2)
        }
    }

    private var steps: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            ForEach(viewModel.steps) { step in
                HStack(spacing: Spacing.row) {
                    IconTile(icon: icon(of: step), tint: step.isAhead ? .neutral : .sage)
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(title(of: step)).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                        Text(detail(of: step)).font(Typography.meta).foregroundStyle(Palette.ink2)
                    }
                    Spacer(minLength: 0)
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("formLink.step.\(step.id)")
            }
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
                .disabled(viewModel.address == nil)
                .accessibilityIdentifier("formLink.shareButton")
                Button(role: .destructive) { confirmsCancel = true } label: { Text("formLink.cancel") }
                    .buttonStyle(.belloDestructive)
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
                Button { viewModel.chooseAnother() } label: { Text("formLink.sendAnother") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("formLink.sendAnotherButton")
            }
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
    }

    // MARK: - Words

    private var firstName: String {
        BidiIsolate.wrap(viewModel.client?.firstName ?? "")
    }

    private func summary(_ link: FormLink) -> String {
        let name = BidiIsolate.wrap(viewModel.client?.name ?? "")
        let form = FormLinkWords.title(of: link, locale: locale)
        let version = FormLinkWords.version(link.target.version, locale: locale)
        return String(localized: LocalizedStringResource(
            "formLink.summary", defaultValue: "\(form) · \(version) · for \(name)"
        ).localized(in: locale))
    }

    private var individualNote: String {
        String(localized: LocalizedStringResource(
            "formLink.individual", defaultValue: "Just for \(firstName): one answer, saved to their record."
        ).localized(in: locale))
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

    private var headerIcon: Icon {
        switch viewModel.linkState {
        case .answered?: .checkCircle
        case .ending?: .clock
        default: .link
        }
    }

    /// An answer that came while she was turning the link off says so; the rest is the state's own name.
    private func headerTitle(_ link: FormLink) -> String {
        guard viewModel.linkState == .answered, link.cancelRequestedAt != nil else {
            return viewModel.linkState?.label ?? ""
        }
        return String(localized: LocalizedStringResource("formLink.step.answered").localized(in: locale))
    }

    private var cancelMessage: String {
        String(localized: LocalizedStringResource(
            "formLink.cancel.confirmMessage", defaultValue: "\(firstName) can no longer answer with it."
        ).localized(in: locale))
    }

    private func icon(of step: FormLinkStep) -> Icon {
        switch step.kind {
        case .created: .link
        case .shared(.copy): .copy
        case .shared: .share
        case .notSent: .share
        case .waiting, .waitingToEnd: .clock
        case .answered: .checkCircle
        case .expired: .alert
        case .cancelRequested, .ended: .close
        }
    }

    private func title(of step: FormLinkStep) -> LocalizedStringResource {
        switch step.kind {
        case .created: "formLink.step.created"
        case .shared(.whatsApp): "formLink.step.shared.whatsApp"
        case .shared(.copy): "formLink.step.shared.copy"
        case .shared(.shareSheet): "formLink.step.shared"
        case .notSent: "formLink.step.notSent"
        case .waiting: "formLink.step.waiting"
        case .answered: "formLink.step.answered"
        case .expired: "formLink.step.expired"
        case .cancelRequested: "formLink.step.cancelRequested"
        case .waitingToEnd: "formLink.step.waitingToEnd"
        case .ended: "formLink.step.ended"
        }
    }

    private func detail(of step: FormLinkStep) -> String {
        switch step.kind {
        case .notSent:
            return words("formLink.step.notSent.detail")
        case .waiting:
            return String(localized: LocalizedStringResource(
                "formLink.step.waiting.where", defaultValue: "It shows here and in \(firstName)'s record"
            ).localized(in: locale))
        case .waitingToEnd:
            return String(localized: LocalizedStringResource(
                "formLink.step.waitingToEnd.detail",
                defaultValue: "If \(firstName) answers first, the answer arrives as usual"
            ).localized(in: locale))
        case .shared(.copy):
            return viewModel.linkState == .copied ? words("formLink.step.copied.detail") : when(step)
        case .expired:
            return when(step) + " · " + words("formLink.step.expired.detail")
        case .ended:
            return when(step) + " · " + words("formLink.step.ended.detail")
        default:
            return when(step)
        }
    }

    private func when(_ step: FormLinkStep) -> String {
        guard let date = step.date else { return "" }
        return formatters.dayAndTime(
            date, now: viewModel.currentDate, today: words("formLink.today"), tomorrow: words("formLink.tomorrow")
        )
    }

    private func words(_ resource: LocalizedStringResource) -> String {
        String(localized: resource.localized(in: locale))
    }

    private var formatters: Formatters {
        let timeZone = profile?.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: timeZone, currencyCode: profile?.profile?.currencyCode ?? "USD")
    }
}
