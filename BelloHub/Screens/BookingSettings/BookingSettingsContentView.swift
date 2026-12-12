//
//  BookingSettingsContentView.swift
//  BelloHub
//

import SwiftUI

/// Booking page, proposal B (MR-BB1 to BB18, D286): the page first. The status card with Go online on top, her page in
/// miniature (every part opens its editor, the part that needs attention carries the outline) with "See the whole
/// page", then three groups in the order she thinks: "On your page" (what clients see, with what is still missing),
/// "How clients book" and "Your hours", right above "What clients see", which follows every time rule. Every control
/// saves as she taps (rule 3).
struct BookingSettingsContentView: View {
    @State private var viewModel: BookingSettingsViewModel
    @State private var showsPauseSheet = false
    @State private var confirmsStop = false
    @State private var showsShareLink = false
    @State private var showsWorkplace = false
    @State private var showsSetPrices = false
    @State private var showsCredentials = false
    @State private var showsFullPage = false
    /// A thumbnail part whose editor is on this screen (the WhatsApp row, BB4): scrolled into view.
    @State private var scrollTarget: PageThumbnail.Part?
    /// Bumped by the thumbnail's WhatsApp part: the field takes the focus once it is in view (BB4).
    @State private var whatsAppFocus = 0
    /// A Go online (or "See what's missing") to show on screen: scroll, announce, move VoiceOver (D261).
    @State private var reveal: MissingReveal?
    @AccessibilityFocusState private var focusedRow: BookingReadiness.Item?
    let publishing: PublishingService
    /// Her sign-in phone: her clients' WhatsApp until she chooses another (D62-1).
    let signInPhone: String?

    @Environment(\.locale) private var locale
    @Environment(\.motionPolicy) private var motion
    @Environment(MainNavigation.self) private var navigation: MainNavigation?

    init(
        service: BookingSetupService, publishing: PublishingService, profile: ProfessionalProfile?,
        services: (any AgendaRepository)? = nil, catalog: (any CatalogRepository)? = nil, signInPhone: String? = nil,
        toasts: ToastService? = nil
    ) {
        self.publishing = publishing
        self.signInPhone = signInPhone
        _viewModel = State(initialValue: BookingSettingsViewModel(
            service: service, profile: profile, services: services, catalog: catalog, toasts: toasts
        ))
    }

    // MARK: - Helpers

    /// Go online, Try again and Take page offline, with what VoiceOver hears once the server answered (S17).
    private var pagePublish: PagePublishActions {
        PagePublishActions(publishing: publishing, toasts: viewModel.toasts)
    }

    private var formatters: Formatters {
        Formatters(locale: locale, timeZone: viewModel.timeZone, currencyCode: viewModel.currencyCode)
    }

    // MARK: - Body

    var body: some View {
        ScrollViewReader { proxy in
            content
                .onChange(of: reveal) { _, reveal in if let reveal { show(reveal, proxy: proxy) } }
                .onChange(of: scrollTarget) { _, target in
                    guard let target else { return }
                    withAnimation(motion.allowsMovement ? Motion.ease(Motion.Duration.fade) : nil) {
                        proxy.scrollTo(target, anchor: .center)
                    }
                    scrollTarget = nil
                }
        }
        .belloSheet(isPresented: $showsSetPrices) {
            SetPricesView { viewModel.appear() }
        }
        .belloSheet(isPresented: $showsFullPage) {
            PagePreviewSheet { try await publishing.createPagePreview() }
        }
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                notices
                linkSection
                // Her page is online: the first booking request should not arrive without a sound (ENTRY-02).
                NotificationOfferSection(
                    isPageLive: publishing.state.isLive, identifier: "bookingSettings.notificationOffer"
                )
                PageThumbnailCard(
                    thumbnail: viewModel.thumbnail(formatters: formatters), onOpen: open, onSeeWhole: seeWholePage
                )
                onPageSection
                HowClientsBookSection(viewModel: viewModel, formatters: formatters) { showsPauseSheet = true }
                YourHoursSection(viewModel: viewModel)
                SlotPreviewSection(viewModel: viewModel)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .screenMist()
        .navigationTitle(Text("bookingSettings.title"))
        .navigationBarTitleDisplayMode(.inline)
        // The publish failure is shown here in place, so the app-wide toaster stays quiet (toasts.md S69).
        .publishFailureShownInPlace()
        .refreshable { await viewModel.loadAsync() }
        .task {
            await viewModel.loadAsync()
            revealIfAsked()
        }
        .onAppear { viewModel.appear() }
        .belloSheet(isPresented: $showsPauseSheet) {
            PauseSheet(viewModel: viewModel, formatters: formatters)
        }
        .navigationDestination(isPresented: $showsShareLink) { shareLinkScreen }
        .navigationDestination(isPresented: $showsWorkplace) {
            WorkplaceView(editor: viewModel.editor, businessRegion: viewModel.regionCode, toasts: viewModel.toasts)
        }
        .navigationDestination(isPresented: $showsCredentials) { CredentialsView() }
    }

    // MARK: - Sections

    private var linkSection: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            BookingLinkCard(
                link: viewModel.link,
                shareMessage: ShareTexts(
                    localization: viewModel.localization, professionalName: viewModel.professionalName,
                    displayLink: viewModel.link?.display ?? ""
                ).shareMessage,
                isCopied: viewModel.copiedLink, state: publishing.state, onCopy: viewModel.copyLink,
                onGoOnline: goOnline, missingCount: viewModel.missingMinimums.count,
                onSeeMissing: { reveal = MissingReveal(warns: false) }, formatters: formatters,
                chooseAddress: {
                    NavigationLink { shareLinkScreen } label: { Text("bookingSettings.link.noAddress") }
                }
            )
            if publishing.state.isLive { stopButton }
        }
    }

    private var stopButton: some View {
        Button(role: .destructive) { confirmsStop = true } label: { Text("publish.action.stop") }
            .buttonStyle(.belloDestructive)
            .accessibilityIdentifier("bookingSettings.stopButton")
            .anchoredConfirmation(Text("publish.stop.confirmTitle"), isPresented: $confirmsStop) {
                Button("publish.stop.confirm", role: .destructive) { pagePublish.stop() }
                    .accessibilityIdentifier("bookingSettings.stopConfirmButton")
                Button("common.cancel", role: .cancel) {}
                    .accessibilityIdentifier("bookingSettings.stopCancelButton")
            } message: {
                Text("publish.stop.confirmMessage")
            }
    }

    private var shareLinkScreen: some View {
        ShareLinkView(
            editor: viewModel.editor, publishing: publishing, displayName: viewModel.displayName,
            businessName: viewModel.businessName, localization: viewModel.localization, toasts: viewModel.toasts
        )
    }

    private var onPageSection: some View {
        BookingReadinessSection(
            viewModel: viewModel,
            publishing: publishing,
            hoursSummary: AvailabilityText(formatters: formatters, firstWeekday: viewModel.firstWeekday)
                .weekSummary(of: viewModel.availability),
            focus: $focusedRow,
            onOpenShareLink: { showsShareLink = true },
            onOpenWorkplace: { showsWorkplace = true },
            onOpenSetPrices: { showsSetPrices = true },
            onOpenMissing: open,
            extras: {
                PagePartsCard(viewModel: viewModel, signInPhone: signInPhone, whatsAppFocus: whatsAppFocus) {
                    shareLinkScreen
                }
            }
        )
    }
}

// MARK: - The thumbnail (BB2, BB11)

private extension BookingSettingsContentView {
    /// Each part of the thumbnail opens the screen its row opens: nothing new, one more door.
    func open(_ part: PageThumbnail.Part) {
        switch part {
        case .link: showsShareLink = true
        case .name: navigation?.morePath.append(.account)
        case .place: showsWorkplace = true
        case .training: showsCredentials = true
        case .services where viewModel.servicesRowOpensSetPrices: showsSetPrices = true
        case .services: navigation?.morePath.append(.services)
        case .book: navigation?.morePath.append(.availability)
        case .whatsApp:
            scrollTarget = .whatsApp
            whatsAppFocus += 1
        }
    }

    /// The preview lives under her address; with none yet, choosing it comes first.
    func seeWholePage() {
        if viewModel.hasConfiguredLink { showsFullPage = true } else { showsShareLink = true }
    }
}

// MARK: - Go online (D261)

private extension BookingSettingsContentView {
    /// Go online publishes only when nothing required is missing. Otherwise it validates in place, like a form's
    /// submit: nothing is published and no screen opens; the list shows what is missing (`show`).
    func goOnline() {
        if viewModel.missingMinimums.isEmpty { pagePublish.goOnline() } else { reveal = MissingReveal(warns: true) }
    }

    /// Home's card or Quick access asked for "what's missing" (`MainNavigation.bookingPageReveal`): shown once.
    func revealIfAsked() {
        guard let navigation, let asked = navigation.bookingPageReveal else { return }
        navigation.bookingPageReveal = nil
        reveal = asked
    }

    /// Scrolls to "Before going online", lights the missing rows (2 s; with Reduce Motion no animation and the outline
    /// stays), and for a Go online says the warning line to VoiceOver before moving it to the first missing row.
    func show(_ request: MissingReveal, proxy: ScrollViewProxy) {
        defer { reveal = nil }
        let keepsLit = !motion.allowsMovement
        guard let first = viewModel.showMissing(warns: request.warns, keepsLit: keepsLit) else { return }
        withAnimation(keepsLit ? nil : Motion.ease(Motion.Duration.fade)) {
            proxy.scrollTo(BookingReadinessScroll.id, anchor: .top)
        }
        if request.warns {
            let words = BookingReadinessScroll.missingLine(viewModel.missingMinimums.count).resolved(in: locale)
            var announcement = AttributedString(words)
            // High: the focus move right after must not cut the sentence off.
            announcement.accessibilitySpeechAnnouncementPriority = .high
            AccessibilityNotification.Announcement(announcement).post()
        }
        focusedRow = first
    }

    func open(_ item: GoOnlineMinimums.Item) {
        switch item {
        case .link: showsShareLink = true
        case .place: showsWorkplace = true
        case .services: navigation?.morePath.append(.services)
        case .hours: navigation?.morePath.append(.availability)
        case .name: navigation?.morePath.append(.account)
        }
    }
}

// MARK: - Notices

private extension BookingSettingsContentView {
    /// One slot, the most serious first (D125): the others fold into the stack's "N notices" line.
    var orderedNotices: [BookingPageNotice] {
        BookingPageNotices.ordered(
            // A live page with no bookable service has its one line with the reason (B6), not a second notice.
            state: publishing.state == .blocked(.needsService) ? .online : publishing.state,
            hasSaveError: viewModel.saveErrorMessage != nil,
            hasLoadError: viewModel.errorMessage != nil
        )
    }

    @ViewBuilder
    var notices: some View {
        let ordered = orderedNotices
        if !ordered.isEmpty {
            NoticeStack(notices: ordered, identifier: "bookingSettings.notices") { notice in
                noticeRow(notice)
            }
        }
    }

    @ViewBuilder
    func noticeRow(_ notice: BookingPageNotice) -> some View {
        switch notice {
        case .publishBlocked:
            if case .blocked(let reason) = publishing.state {
                PublishBlockedNotice(reason: reason)
                    .accessibilityElement(children: .contain)
                    .accessibilityIdentifier("bookingSettings.publishBlocked")
            }
        case .publishFailure:
            if case .error(let failure, let wasOnline) = publishing.state {
                PublishFailureNotice(
                    failure: failure, wasOnline: wasOnline, identifier: "bookingSettings.publishError",
                    onRetry: pagePublish.retry
                )
            }
        case .saveError:
            if let message = viewModel.saveErrorMessage {
                ErrorNotice(message: message, actionTitle: "bookingSetup.dismiss", action: viewModel.dismissSaveError)
                    .accessibilityIdentifier("bookingSettings.saveError")
            }
        case .loadError:
            if let message = viewModel.errorMessage {
                ErrorNotice(message: message, actionTitle: "bookingSetup.retry", action: viewModel.load)
                    .accessibilityIdentifier("bookingSettings.error")
            }
        }
    }
}
