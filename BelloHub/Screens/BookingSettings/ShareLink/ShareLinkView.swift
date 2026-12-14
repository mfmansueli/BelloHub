//
//  ShareLinkView.swift
//  BelloHub
//

import SwiftUI

/// 6.8 Share your link (MR-B6). "Your link" is a row that opens the "Your link" sheet (`LinkAddressSheet`, MR-B7,
/// Save in the corner); the rest is action: the QR code with Share and Copy link side by side, a printable table card,
/// and "Where to put it" (Instagram bio, WhatsApp greeting), each a row with Copy. Until she goes online (S8) a notice
/// says the link does not work yet. Pushed from the booking page settings.
struct ShareLinkView: View {
    @State private var viewModel: ShareLinkViewModel
    @State private var cardImage: Image?
    @State private var showsPage = false
    @State private var editsAddress = false
    let publishing: PublishingService
    let toasts: ToastService?

    @Environment(\.locale) private var locale

    init(
        editor: BookingSetupEditor, publishing: PublishingService, displayName: String, businessName: String,
        localization: AppLocalization, toasts: ToastService? = nil
    ) {
        self.publishing = publishing
        self.toasts = toasts
        _viewModel = State(initialValue: ShareLinkViewModel(
            editor: editor, displayName: displayName, businessName: businessName, localization: localization,
            booking: publishing.repository, toasts: toasts
        ))
    }

    /// Go online and Try again, with what VoiceOver hears once the server answered (S17).
    private var pagePublish: PagePublishActions {
        PagePublishActions(publishing: publishing, toasts: toasts)
    }

    private var isPublishing: Bool {
        if case .publishing = publishing.state { true } else { false }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.section) {
                if let message = viewModel.errorMessage {
                    ErrorNotice(message: message, actionTitle: "bookingSetup.dismiss", action: viewModel.dismissError)
                        .accessibilityIdentifier("shareLink.saveError")
                }
                addressRow
                if let link = viewModel.savedLink, let texts = viewModel.texts {
                    publishNotice
                    qrCard(link: link, texts: texts)
                    tableCard(texts: texts)
                    whereToPutIt(texts: texts)
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .scrollDismissesKeyboard(.interactively)
        .screenMist()
        .navigationTitle(Text("shareLink.title"))
        .navigationBarTitleDisplayMode(.inline)
        // The publish failure is shown here in place, so the app-wide toaster stays quiet (toasts.md S69).
        .publishFailureShownInPlace()
        .onAppear { viewModel.appear() }
        // What she typed and did not save goes with the sheet: the row and the next opening show the saved address.
        .belloSheet(isPresented: $editsAddress, onDismiss: viewModel.resetDraft) { addressSheet }
        .task(id: viewModel.savedLink) { renderCard() }
    }

    // MARK: - Publishing

    /// Online (the link works), preview (it does not yet, with the button that puts her online) or the failure. One
    /// notice at a time (D125, `ShareLinkNotices`): a block or a failure waits for her, so the status line waits.
    @ViewBuilder
    private var publishNotice: some View {
        let notice = ShareLinkNotices.ordered(state: publishing.state).first
        switch notice {
        case .publishFailure:
            if case .error(let failure, let wasOnline) = publishing.state {
                PublishFailureNotice(
                    failure: failure, wasOnline: wasOnline, identifier: "shareLink.publishError",
                    onRetry: pagePublish.retry
                )
            }
        case .publishBlocked:
            if case .blocked(let reason) = publishing.state {
                PublishBlockedNotice(reason: reason)
                    .accessibilityElement(children: .contain)
                    .accessibilityIdentifier("shareLink.publishBlocked")
            }
        case .status, nil:
            EmptyView()
        }
        if publishing.state.isLive {
            if notice == .status {
                StatusLine(text: Text("shareLink.online.title"), icon: .check)
                    .accessibilityIdentifier("shareLink.online")
            }
            // The page just went online: the first booking request should not arrive without a sound (ENTRY-02).
            NotificationOfferSection(isPageLive: true, identifier: "shareLink.notificationOffer")
            if let link = viewModel.savedLink {
                // She sees what her clients see, inside the app (SET-04).
                Button { showsPage = true } label: {
                    Label { Text("bookingSettings.link.viewPage") } icon: { Image(icon: .globe) }
                }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("shareLink.viewPageButton")
                .safariCover(isPresented: $showsPage, url: link.url)
            }
        } else {
            if notice == .status {
                notOnlineNotice
                    .accessibilityIdentifier("shareLink.notOnline")
            }
            Button { pagePublish.goOnline() } label: { Text("publish.action.goOnline") }
            .buttonStyle(.belloPrimary)
            .buttonLoading(isPublishing)
            .accessibilityIdentifier("shareLink.goOnlineButton")
        }
    }

    /// "Not online yet" before her first publish; "Offline" once she took the page offline, because the link still
    /// opens a page that says she is not taking bookings.
    @ViewBuilder
    private var notOnlineNotice: some View {
        if publishing.state == .stopped {
            StatusLine(
                title: Text(PublishStatusText.stoppedTitle.localized(in: locale)),
                text: Text(PublishStatusText.linkStatus(.stopped).localized(in: locale)),
                icon: .info
            )
        } else {
            StatusLine(
                title: Text("shareLink.notOnline.title"), text: Text("shareLink.notOnline.message"), icon: .info
            )
        }
    }

    // MARK: - Address

    /// "Your link · bellohub.app/maria", or "Choose your link" before she has one; it opens the sheet.
    private var addressRow: some View {
        ListCard {
            Button { editsAddress = true } label: {
                SettingsRow(
                    icon: .link, area: .agenda, title: Text("shareLink.address.title"),
                    subtitle: viewModel.savedLink.map { Text(verbatim: $0.display) }
                        ?? Text("bookingSettings.link.noAddress"),
                    showsChevron: true
                )
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("shareLink.addressRow")
        }
        .environment(\.isOnMist, false)
    }

    private var addressSheet: some View {
        LinkAddressSheet(
            checker: viewModel.checker, host: viewModel.host, suggestions: viewModel.suggestions,
            savedSlug: viewModel.editor.setup.slug, identifierPrefix: "shareLink",
            asksBeforeSaving: { slug in
                AddressChangeRule.needsWarning(
                    savedSlug: viewModel.editor.setup.slug, newSlug: slug, state: publishing.state
                )
            },
            failure: { viewModel.addressSaveError },
            onSave: saveAddress
        )
    }

    /// Her own choice of address, made here: this device claims it with its next publish (D205). Any other address
    /// difference follows the one the server holds.
    private func saveAddress(_ slug: String) async -> Bool {
        guard await viewModel.saveAddress() else { return false }
        publishing.chooseAddress(slug)
        return true
    }

    // MARK: - Link

    /// The QR code with its caption, and Share and Copy link side by side under it (MR-B6).
    private func qrCard(link: BookingLink, texts: ShareTexts) -> some View {
        VStack(spacing: Spacing.row) {
            if let image = viewModel.qrImage {
                Image(decorative: image, scale: 1)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 220)
                    .accessibilityElement()
                    .accessibilityLabel(Text(verbatim: SpokenLabel.clean(LocalizedStringResource(
                        "shareLink.qr.label", defaultValue: "QR code for \(link.display)"
                    ).resolved(in: locale))))
                    .accessibilityIdentifier("shareLink.qr")
            }
            Text(spoken: texts.qrCaption, locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
            // One above the other when the words do not fit side by side (`FittingRow`).
            FittingRow(spacing: Spacing.sm, fillsWidth: true) {
                ClientLinkShareButton(message: ClientLinkMessage(sentence: texts.shareMessage, url: link.url)) {
                    Label { Text("shareLink.share") } icon: { Image(icon: .share) }
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("shareLink.shareButton")
                Button { viewModel.copyLink() } label: {
                    Label {
                        Text(viewModel.copied == .link ? "shareLink.copied" : "shareLink.copy")
                    } icon: { Image(icon: viewModel.copied == .link ? .check : .copy) }
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("shareLink.copyButton")
            }
            .padding(.top, Spacing.xs)
        }
        .padding(Spacing.lg)
        .frame(maxWidth: .infinity)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
    }

    /// The printable table card, once it is drawn.
    @ViewBuilder
    private func tableCard(texts: ShareTexts) -> some View {
        if let cardImage {
            ShareLink(item: cardImage, preview: SharePreview(Text(verbatim: texts.cardTitle), image: cardImage)) {
                Label { Text("shareLink.card") } icon: { Image(icon: .download) }
            }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("shareLink.cardButton")
        }
    }

    private func whereToPutIt(texts: ShareTexts) -> some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader("shareLink.section.where", placement: .inline)
            ListCard(dividerInset: Spacing.md + IconTile.side + Spacing.row) {
                CopyTextRow(
                    icon: .image, area: .agenda, title: "shareLink.instagram.title", text: texts.instagramBio,
                    isCopied: viewModel.copied == .instagram, identifier: "shareLink.instagramCopy",
                    action: viewModel.copyInstagram
                )
                CopyTextRow(
                    icon: .chat, area: .messages, title: "shareLink.whatsapp.title",
                    text: texts.whatsAppGreeting, isCopied: viewModel.copied == .whatsApp,
                    identifier: "shareLink.whatsappCopy", action: viewModel.copyWhatsApp
                )
            }
            .environment(\.isOnMist, false)
        }
    }
}

// MARK: - Words and drawing

extension ShareLinkView {
    private func renderCard() {
        guard let link = viewModel.savedLink, let texts = viewModel.texts, let qr = viewModel.qrImage else {
            cardImage = nil
            return
        }
        cardImage = TableCardRenderer.image(for: TableCardView(
            title: texts.cardTitle, subtitle: texts.cardSubtitle, displayLink: link.display, qr: qr
        ))
    }
}
