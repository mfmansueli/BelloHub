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
    let onCancelled: () -> Void

    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile: ProfileService?
    @State private var confirmsCancel = false

    var body: some View {
        if let link = viewModel.link {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    header(link)
                    if viewModel.linkState?.isOpen == true { addressCard }
                    steps
                    Text(footnote)
                        .font(Typography.footnote).foregroundStyle(Palette.ink2)
                        .accessibilityIdentifier("formLink.footnote")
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
            IconTile(icon: viewModel.linkState == .answered ? .checkCircle : .link, tint: .sage)
            Text(viewModel.linkState?.label ?? "")
                .font(Typography.title).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("formLink.title")
            Text(summary(link))
                .font(Typography.meta).foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("formLink.summary")
            stateChip
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var stateChip: some View {
        switch viewModel.linkState {
        case .answered?:
            StatusChip(label: "formLink.chip.answered", style: StatusPalette.completed)
                .accessibilityIdentifier("formLink.chip")
        case .expired?:
            StatusChip(label: "formLink.chip.expired", style: StatusPalette.attention)
                .accessibilityIdentifier("formLink.chip")
        case .created?, .shared?:
            StatusChip(label: "formLink.chip.waiting", style: StatusPalette.pending)
                .accessibilityIdentifier("formLink.chip")
        case nil:
            EmptyView()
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
                    IconTile(icon: icon(of: step), tint: step.kind == .waiting ? .neutral : .sage)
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
                            Task { if await viewModel.cancelLinkAsync() { onCancelled() } }
                        } label: { Text("formLink.cancel.confirm") }
                            .accessibilityIdentifier("formLink.cancelConfirmButton")
                        Button(role: .cancel) {} label: { Text("formLink.cancel.keep") }
                    } message: {
                        Text(cancelMessage)
                    }
            } else {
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

    private var footnote: String {
        String(localized: LocalizedStringResource(
            "formLink.footnote",
            defaultValue: """
            Creating the link sends nothing: \(firstName) gets it only when you share it. \
            Bello Hub doesn't know if the message was delivered or read.
            """
        ).localized(in: locale))
    }

    private var cancelMessage: String {
        String(localized: LocalizedStringResource(
            "formLink.cancel.confirmMessage", defaultValue: "\(firstName) can no longer answer with it."
        ).localized(in: locale))
    }

    private func icon(of step: FormLinkStep) -> Icon {
        switch step.kind {
        case .created: .link
        case .shared: .share
        case .waiting: .clock
        case .answered: .checkCircle
        case .expired: .alert
        }
    }

    private func title(of step: FormLinkStep) -> LocalizedStringResource {
        switch step.kind {
        case .created: "formLink.step.created"
        case .shared(.whatsApp): "formLink.step.shared.whatsApp"
        case .shared(.copy): "formLink.step.shared.copy"
        case .shared(.shareSheet): "formLink.step.shared"
        case .waiting: "formLink.step.waiting"
        case .answered: "formLink.step.answered"
        case .expired: "formLink.step.expired"
        }
    }

    private func detail(of step: FormLinkStep) -> String {
        switch step.kind {
        case .waiting:
            return String(localized: LocalizedStringResource("formLink.step.waiting.detail").localized(in: locale))
        case .answered:
            return String(localized: LocalizedStringResource("formLink.step.answered.detail").localized(in: locale))
        default:
            guard let date = step.date else { return "" }
            return formatters.dayAndTime(
                date, now: viewModel.currentDate,
                today: String(localized: LocalizedStringResource("formLink.today").localized(in: locale)),
                tomorrow: String(localized: LocalizedStringResource("formLink.tomorrow").localized(in: locale))
            )
        }
    }

    private var formatters: Formatters {
        let timeZone = profile?.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: timeZone, currencyCode: profile?.profile?.currencyCode ?? "USD")
    }
}
