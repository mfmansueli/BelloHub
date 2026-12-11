//
//  BookingSettingsContentView.swift
//  BelloHub
//

import SwiftUI

/// The booking page settings: her link, whether the page takes bookings (with the pause and its return date),
/// approval of new clients, guests per booking and the booking rules, with doors to her hours, her cancellation rules
/// and her no-show protection. Every switch saves as she taps it.
struct BookingSettingsContentView: View {
    @State private var viewModel: BookingSettingsViewModel
    @State private var showsPauseSheet = false
    @State private var confirmsStop = false
    @State private var showsShareLink = false
    @State private var showsWorkplace = false
    @State private var showsSetPrices = false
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
        services: (any AgendaRepository)? = nil, signInPhone: String? = nil, toasts: ToastService? = nil
    ) {
        self.publishing = publishing
        self.signInPhone = signInPhone
        _viewModel = State(initialValue: BookingSettingsViewModel(
            service: service, profile: profile, services: services, toasts: toasts
        ))
    }

    // MARK: - Helpers

    /// Go online, Try again and Take page offline, with what VoiceOver hears once the server answered (S17).
    private var pagePublish: PagePublishActions {
        PagePublishActions(publishing: publishing, toasts: viewModel.toasts)
    }

    private var formatters: Formatters {
        Formatters(locale: locale, timeZone: viewModel.timeZone, currencyCode: "EUR")
    }

    // MARK: - Body

    var body: some View {
        ScrollViewReader { proxy in
            content.onChange(of: reveal) { _, reveal in if let reveal { show(reveal, proxy: proxy) } }
        }
        .belloSheet(isPresented: $showsSetPrices) {
            SetPricesView { viewModel.appear() }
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
                readinessSection
                takingBookings
                PagePhotoSection(viewModel: viewModel)
                ClientWhatsAppSection(viewModel: viewModel, signInPhone: signInPhone)
                WorkplaceRowSection(viewModel: viewModel)
                BookingRulesSection(viewModel: viewModel)
                SlotPreviewSection(viewModel: viewModel)
                FooterNote(text: "bookingSetup.footer.autosave", icon: .lock)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .background(Palette.bg)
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
                onSeeMissing: { reveal = MissingReveal(warns: false) },
                chooseAddress: {
                    NavigationLink { shareLinkScreen } label: { Text("bookingSettings.link.noAddress") }
                }
            )
            ListCard(dividerInset: 72) {
                NavigationLink { shareLinkScreen } label: {
                    SettingsRow(icon: .qr, area: .agenda, title: Text("bookingSettings.link.more"), showsChevron: true)
                }
                .buttonStyle(.belloRow)
                .accessibilityIdentifier("bookingSettings.shareRow")
            }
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

    private var readinessSection: some View {
        BookingReadinessSection(
            viewModel: viewModel,
            publishing: publishing,
            hoursSummary: AvailabilityText(formatters: formatters, firstWeekday: viewModel.firstWeekday)
                .weekSummary(of: viewModel.availability),
            focus: $focusedRow,
            onOpenShareLink: { showsShareLink = true },
            onOpenWorkplace: { showsWorkplace = true },
            onOpenSetPrices: { showsSetPrices = true },
            onOpenMissing: open
        )
        .navigationDestination(isPresented: $showsShareLink) {
            shareLinkScreen
        }
        .navigationDestination(isPresented: $showsWorkplace) {
            WorkplaceView(editor: viewModel.editor, businessRegion: viewModel.regionCode, toasts: viewModel.toasts)
        }
    }

    private var takingBookings: some View {
        SettingsSection(title: "bookingSettings.section.taking") {
            ListCard(dividerInset: Spacing.md) {
                ToggleRow(
                    title: text("bookingSettings.accepting.title"),
                    subtitle: viewModel.isAccepting ? nil : text("bookingSettings.accepting.pausedSubtitle"),
                    isOn: Binding(
                        get: { viewModel.isAccepting },
                        set: { open in
                            if open { Task { await viewModel.resume() } } else { showsPauseSheet = true }
                        }
                    ),
                    identifier: "bookingSettings.acceptingSwitch"
                )
                if !viewModel.isAccepting { pauseDetails }
                ToggleRow(
                    title: text("bookingSettings.confirmNew.title"),
                    subtitle: text("bookingSettings.confirmNew.subtitle"),
                    isOn: Binding(
                        get: { viewModel.setup.page.confirmNewClients }, set: viewModel.setConfirmNewClients
                    ),
                    identifier: "bookingSettings.confirmNewSwitch"
                )
                guestsRow
            }
        }
    }

    /// While paused: the return date (or "not sure yet"), the way to change it and the way to open bookings again.
    private var pauseDetails: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            if let returnDate = viewModel.returnDate {
                datePickerRow(returnDate)
                Button { Task { await viewModel.setReturnDate(nil) } } label: { Text("bookingSettings.backOn.clear") }
                    .buttonStyle(.belloLink)
                    .accessibilityIdentifier("bookingSettings.clearReturnDateButton")
            } else {
                noReturnDateRow
            }
            Text("bookingSettings.paused.note").font(Typography.footnote).foregroundStyle(Palette.ink2)
            Button { Task { await viewModel.resume() } } label: { Text("bookingSettings.resume") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("bookingSettings.resumeButton")
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func datePickerRow(_ returnDate: Date) -> some View {
        DatePicker(
            selection: Binding(get: { returnDate }, set: { date in Task { await viewModel.setReturnDate(date) } }),
            in: viewModel.earliestReturnDate..., displayedComponents: .date
        ) {
            Text("bookingSettings.backOn").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
        }
        .environment(\.timeZone, formatters.timeZone)
        .environment(\.calendar, formatters.calendar)
        .accessibilityIdentifier("bookingSettings.returnDatePicker")
    }

    @ViewBuilder
    private var noReturnDateRow: some View {
        LabeledValueRow("bookingSettings.backOn", style: .setting, placement: .inset) {
            Text("bookingSettings.backOn.none")
        }
        .accessibilityIdentifier("bookingSettings.noReturnDate")
        Button {
            let week = formatters.calendar.date(byAdding: .day, value: 7, to: viewModel.earliestReturnDate)
            Task { await viewModel.setReturnDate(week) }
        } label: {
            Text("bookingSettings.pauseSheet.chooseDate")
        }
        .buttonStyle(.belloLink)
        .accessibilityIdentifier("bookingSettings.chooseReturnDateButton")
    }

    private var guestsRow: some View {
        StepperRow(
            value: Binding(get: { viewModel.setup.page.maxGuests }, set: viewModel.setMaxGuests),
            range: BookingPageSettings.guestRange, identifier: "bookingSettings.guestsStepper",
            spokenValue: Text(guestsValue)
        ) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("bookingSettings.guests.title").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Text("bookingSettings.guests.subtitle").font(Typography.meta).foregroundStyle(Palette.ink2)
                Text(guestsValue).font(Typography.metaStrong).foregroundStyle(Palette.ink)
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
    }

    // MARK: - Words

    private func text(_ key: String.LocalizationValue) -> String {
        String(localized: LocalizedStringResource(key, locale: locale))
    }

    private var guestsValue: String {
        let guests = viewModel.setup.page.maxGuests
        guard guests > 0 else { return text("bookingSettings.guests.none") }
        return LocalizedStringResource("bookingSettings.guests.count", defaultValue: "\(guests) guests")
            .resolved(in: locale)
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
            proxy.scrollTo(BookingReadinessSection.scrollID, anchor: .top)
        }
        if request.warns {
            let words = BookingReadinessSection.missingLineText(viewModel.missingMinimums.count).resolved(in: locale)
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
