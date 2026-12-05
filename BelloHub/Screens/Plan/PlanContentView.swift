//
//  PlanContentView.swift
//  BelloHub
//

import SwiftUI

/// The one Pro screen (D178, canvas design/prototype/plano-pro-2026-12 v4), the same from every door. Without a plan:
/// the hero (the brand icon on its aurora, "Bello Hub PRO" and the door's one line), one headline, three one-line
/// benefits, Annual and Monthly, "Start Pro", one trust line, then Restore · Terms · Privacy and the billing words App
/// Review 3.1.2 asks for. With a plan: her member card, the benefits, Manage subscription and What Pro includes. After
/// a purchase, a one-time welcome covers the screen. Prices are the store's, never typed here.
struct PlanContentView: View {
    @State private var viewModel: PlanViewModel
    /// The page's height between the bars, for `PlanLayout`.
    @State private var visibleHeight: CGFloat = 0

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// Her free registrations, for the line under the wordmark from More (`PlanAllowance`).
    private let registrations: RegistrationUsage?
    /// New clients who booked online and wait for the plan (D61), for that line once all are used.
    private let held: HeldNewClients?
    /// What she calls the people she serves, for the held line.
    private let term: ClientTerm
    /// Her business, on the member card.
    private let businessName: String?
    private let onSettled: ((Bool) -> Void)?

    init(
        subscription: SubscriptionService, door: PlanDoor, registrations: RegistrationUsage? = nil,
        held: HeldNewClients? = nil, term: ClientTerm = .client, businessName: String? = nil,
        toasts: ToastService? = nil, onSettled: ((Bool) -> Void)? = nil
    ) {
        _viewModel = State(initialValue: PlanViewModel(subscription: subscription, door: door, toasts: toasts))
        self.registrations = registrations
        self.held = held
        self.term = term
        self.businessName = businessName
        self.onSettled = onSettled
    }

    private var density: PlanLayout.Density { PlanLayout.density(visibleHeight: visibleHeight, mode: viewModel.mode) }

    private var statusLine: PlanStatusLine? {
        PlanStatusLine(
            door: viewModel.door, state: viewModel.state,
            allowance: PlanAllowance(usage: registrations, state: viewModel.state, mode: viewModel.mode, held: held)
        )
    }

    private var benefits: [PlanBenefit] { PlanBenefit.ordered(for: viewModel.door) }

    // MARK: - Body

    var body: some View {
        ScrollView {
            VStack(spacing: PlanLayout.sectionSpacing(density)) {
                notices
                if viewModel.presentation.showsMember, let membership = viewModel.membership {
                    PlanMemberSection(
                        membership: membership, businessName: businessName, benefits: benefits,
                        onManage: viewModel.manage, onIncluded: viewModel.showIncluded
                    )
                } else {
                    offer
                }
                #if DEBUG
                if viewModel.door == .plan {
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
        // From More the page has its title; a sheet has only its close button, as drawn.
        .navigationTitle(viewModel.door == .plan ? Text("plan.title") : Text(verbatim: ""))
        .navigationBarTitleDisplayMode(.inline)
        .task { await viewModel.load() }
        // A restore, or a plan that arrived from elsewhere: the sheet closes here. After the welcome it closes when the
        // welcome has gone (`onDismiss` below), so two screens never close at once.
        .onChange(of: viewModel.isSettled) { _, settled in
            if settled && !viewModel.hasWelcomed { onSettled?(false) }
        }
        .belloFullScreenCover(
            isPresented: welcomeShown,
            onDismiss: { if viewModel.isSettled { onSettled?(true) } },
            content: { PlanWelcomeView(benefits: benefits, onContinue: viewModel.closeWelcome) }
        )
        .belloSheet(isPresented: Binding(
            get: { viewModel.openedNotice != nil }, set: { if !$0 { viewModel.closeLegalNotice() } }
        )) {
            if let notice = viewModel.openedNotice { LegalNoticeSheet(text: notice) }
        }
        .belloSheet(isPresented: $viewModel.showsIncluded) { PlanIncludedSheet() }
    }

    private var welcomeShown: Binding<Bool> {
        Binding(get: { viewModel.showsWelcome }, set: { if !$0 { viewModel.closeWelcome() } })
    }

    // MARK: - Sections

    private var offer: some View {
        VStack(spacing: PlanLayout.sectionSpacing(density)) {
            PlanHero(line: statusLine, density: density, term: term)
            Text("plan.headline")
                .font(PlanLayout.headlineFont(density, accessibilitySize: dynamicTypeSize.isAccessibilitySize))
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("plan.headline")
            PlanBenefitList(benefits: benefits, spacing: PlanLayout.benefitSpacing(density))
            if viewModel.presentation.showsChoice {
                PlanPeriodChoice(
                    offers: viewModel.offers, isLoading: viewModel.isLoadingOffers, choice: viewModel.choice,
                    savingsText: viewModel.presentation.savingsText,
                    yearlyPerMonthText: viewModel.presentation.yearlyPerMonthText, density: density,
                    onChoose: viewModel.choose
                )
            }
            VStack(spacing: PlanLayout.actionSpacing(density)) {
                primaryAction
                PlanLegalSection(
                    errorMessage: viewModel.legalErrorMessage, isBusy: viewModel.isBusy,
                    onRestore: viewModel.restore, onOpen: viewModel.open
                )
            }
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

    @ViewBuilder
    private var primaryAction: some View {
        if viewModel.presentation.managesSubscription {
            // A payment issue is fixed in her Apple Account, not by buying again.
            Button(action: viewModel.manage) { Text("plan.updatePayment") }
                .buttonStyle(.belloPrimary)
                .accessibilityIdentifier("plan.manageButton")
        } else {
            Button(action: viewModel.buy) { Text("plan.start") }
                .buttonStyle(.belloPrimary)
                .buttonLoading(viewModel.isBusy)
                // `canBuy` is false while buying too; then the spinner says it is working, not a greyed-out button
                // (the style ignores taps meanwhile and `buy()` checks `canBuy` again).
                .disabled(!viewModel.canBuy && !viewModel.isBusy)
                .accessibilityIdentifier("plan.buyButton")
                // Still while it cannot be tapped or works.
                .shineSweep(isActive: viewModel.canBuy)
        }
    }

    // MARK: - Texts

    private func noticeTitle(_ notice: PlanViewModel.Notice) -> LocalizedStringKey {
        switch notice {
        case .restored: "plan.notice.restored"
        case .nothingToRestore: "plan.notice.nothingToRestore"
        case .pending: "plan.notice.pending"
        case .failed: "plan.notice.failed"
        }
    }
}
