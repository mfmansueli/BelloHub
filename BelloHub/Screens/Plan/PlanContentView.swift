//
//  PlanContentView.swift
//  BelloHub
//

import SwiftUI

/// The one plan (D33) on one page (owner, 2026-11-29: nothing to scroll at the default text size, `PlanLayout`): the
/// hero with her status and, without a plan, the ring of free registrations left; what is included; monthly and yearly
/// side by side; the purchase button, the screen's one shining element; then the small print App Review 3.1.2 asks
/// next to a subscription and the row of links (Restore purchases, Terms, Privacy). Prices are the store's
/// `displayPrice`, never typed here. In paywall form a headline explains the limit and reminds her that nothing is
/// lost, in place of the hero.
struct PlanContentView: View {
    @State private var viewModel: PlanViewModel
    /// The page's height between the bars, for `PlanLayout`.
    @State private var visibleHeight: CGFloat = 0

    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss
    /// Why it opened, in place of the paywall's headline (12A).
    private let intro: PlanIntro?
    /// Her free registrations, for the hero's ring without a plan (`PlanAllowance`).
    private let registrations: RegistrationUsage?
    /// New clients who booked online and wait for the plan (D61), for the ring's caption once all are used.
    private let held: HeldNewClients?
    /// What she calls the people she serves, for the held caption.
    private let term: ClientTerm

    init(
        subscription: SubscriptionService, mode: PlanViewModel.Mode, intro: PlanIntro? = nil,
        registrations: RegistrationUsage? = nil, held: HeldNewClients? = nil, term: ClientTerm = .client,
        toasts: ToastService? = nil
    ) {
        _viewModel = State(initialValue: PlanViewModel(subscription: subscription, mode: mode, toasts: toasts))
        self.intro = intro
        self.registrations = registrations
        self.held = held
        self.term = term
    }

    private var density: PlanLayout.Density { PlanLayout.density(visibleHeight: visibleHeight, mode: viewModel.mode) }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PlanLayout.sectionSpacing(density)) {
                if viewModel.mode == .paywall { paywallIntro }
                notices
                if viewModel.mode == .plan {
                    PlanHero(
                        state: viewModel.state,
                        allowance: PlanAllowance(
                            usage: registrations, state: viewModel.state, mode: viewModel.mode, held: held
                        ),
                        density: density, term: term
                    )
                }
                features
                if viewModel.presentation.showsChoice {
                    PlanPeriodChoice(
                        offers: viewModel.offers, isLoading: viewModel.isLoadingOffers, choice: viewModel.choice,
                        savingsPercent: viewModel.presentation.savingsPercent, density: density,
                        onChoose: viewModel.choose
                    )
                }
                VStack(spacing: PlanLayout.actionSpacing(density)) {
                    primaryAction
                    notNow
                    PlanLegalSection(
                        errorMessage: viewModel.legalErrorMessage, isBusy: viewModel.isBusy,
                        onRestore: viewModel.restore, onOpen: viewModel.open
                    )
                }
                #if DEBUG
                if viewModel.mode == .plan {
                    PlanTestingAccessSection()
                    PlanTestResetSection()
                }
                #endif
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, PlanLayout.topPadding(density))
            .padding(.bottom, Spacing.sm)
            .environment(\.isOnMist, true)
        }
        // The container is the page between the bars (the insets are already outside it).
        .onScrollGeometryChange(for: CGFloat.self) { geometry in geometry.containerSize.height } action: { _, height in
            visibleHeight = height
        }
        .background { MistBackdrop() }
        .navigationTitle(Text("plan.title"))
        // The paywall is a sheet: an inline bar, and the headline that explains the limit sits in the content.
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
        .belloSheet(isPresented: Binding(
            get: { viewModel.openedNotice != nil }, set: { if !$0 { viewModel.closeLegalNotice() } }
        )) {
            if let notice = viewModel.openedNotice { LegalNoticeSheet(text: notice) }
        }
    }

    // MARK: - Sections

    @ViewBuilder
    private var paywallIntro: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            title.font(PlanLayout.titleFont(density)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("paywall.title")
            if PlanLayout.showsPaywallMessage(density) {
                message.font(Typography.body).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("paywall.message")
            }
        }
        // Level 1 (D125): a reassurance is a line, not a box, so the page keeps its room for the plan. The intro's own
        // message already says it.
        if intro == nil {
            StatusLine(text: Text("paywall.reassurance"), icon: .lock)
                .accessibilityIdentifier("paywall.reassurance")
        }
    }

    private var title: Text { intro.map { Text($0.title) } ?? Text("paywall.title") }

    private var message: Text { intro.map { Text($0.message) } ?? Text("paywall.message") }

    @ViewBuilder
    private var notNow: some View {
        if let intro {
            Button { dismiss() } label: { Text(intro.notNow) }
                .buttonStyle(.belloTertiary)
                .accessibilityIdentifier(intro.notNowIdentifier)
        }
    }

    @ViewBuilder
    private var notices: some View {
        if let message = viewModel.offersErrorMessage {
            ErrorNotice(message: message, actionTitle: "plan.retry", action: viewModel.retry)
                .accessibilityIdentifier("plan.error")
        }
        // A purchase that failed is a card (level 3); the other outcomes only confirm, as a line (D125).
        if let notice = viewModel.displayedNotice {
            if notice == .failed {
                InlineNotice(style: .warning, title: noticeTitle(notice))
                    .accessibilityIdentifier("plan.notice")
            } else {
                StatusLine(text: Text(noticeTitle(notice)), icon: notice == .pending ? .clock : .check)
                    .accessibilityIdentifier("plan.notice")
            }
        }
    }

    /// What every plan includes: one short line each, with the confirmed-green check; no card and no title, so the
    /// page fits.
    private var features: some View {
        VStack(alignment: .leading, spacing: PlanLayout.featureSpacing(density)) {
            ForEach(PlanPresentation.features(leading: intro?.feature), id: \.self) { key in
                HStack(alignment: .firstTextBaseline, spacing: Spacing.row) {
                    Image(icon: .check).foregroundStyle(Palette.sageText).accessibilityHidden(true)
                    Text(LocalizedStringKey(key)).font(PlanLayout.featureFont(density))
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("plan.features")
    }

    @ViewBuilder
    private var primaryAction: some View {
        if viewModel.presentation.managesSubscription {
            // A payment issue is fixed in her Apple Account (Manage subscription), not by buying again.
            Button(action: viewModel.manage) {
                Text(viewModel.state == .paymentIssue ? "plan.updatePayment" : "plan.manage")
            }
            .buttonStyle(.belloPrimary)
            .accessibilityIdentifier("plan.manageButton")
        } else {
            Button(action: viewModel.buy) {
                Text(buyTitle).motionNumber(buyTitle)
            }
            .buttonStyle(.belloPrimary)
            .buttonLoading(viewModel.isBusy)
            // `canBuy` is false while buying too; then the spinner says it is working, not a greyed-out button
            // (the style ignores taps meanwhile and `buy()` checks `canBuy` again).
            .disabled(!viewModel.canBuy && !viewModel.isBusy)
            .accessibilityIdentifier("plan.buyButton")
            // The screen's one shining element (owner, 2026-11-29); still while it cannot be tapped or works.
            .shineSweep(isActive: viewModel.canBuy)
        }
    }

    // MARK: - Texts

    private var buyTitle: String {
        guard let offer = viewModel.chosenOffer else { return String(interface: LocalizedStringResource(
            "plan.buy.choose"
        )) }
        let period = String(localized: offer.period.label.localized(in: locale))
        return String(localized: LocalizedStringResource(
            "plan.buy", defaultValue: "Continue with \(period)"
        ).localized(in: locale))
    }

    private func noticeTitle(_ notice: PlanViewModel.Notice) -> LocalizedStringKey {
        switch notice {
        case .purchased: "plan.notice.purchased"
        case .restored: "plan.notice.restored"
        case .nothingToRestore: "plan.notice.nothingToRestore"
        case .pending: "plan.notice.pending"
        case .failed: "plan.notice.failed"
        }
    }
}
