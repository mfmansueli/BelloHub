//
//  PlanViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of Plan (7.3) and of the paywall (the same screen opened as a sheet from every door, D178): the
/// period she picked, purchase, restore and manage, with the store's answers turned into a notice, the welcome once a
/// purchase goes through, and the Terms and the Privacy Policy to read before buying (App Review 3.1.2).
@MainActor
@Observable
final class PlanViewModel {
    enum Mode: Equatable, Sendable {
        /// From More: her plan.
        case plan
        /// From the registration gate (D42): the free registrations are used.
        case paywall
    }

    /// A purchase is not a notice: it opens the welcome (`showsWelcome`).
    enum Notice: Equatable, Sendable {
        case restored
        case nothingToRestore
        case pending
        case failed
    }

    let door: PlanDoor
    var mode: Mode { door.mode }
    private(set) var choice: PlanPeriod
    /// She tapped a card: the store's later answer must not move her choice.
    private var hasChosen = false
    private(set) var isBusy = false
    private(set) var notice: Notice?
    private(set) var openedNotice: LegalNoticeText?
    private(set) var legalErrorMessage: String?
    /// "What Pro includes", from her member card.
    var showsIncluded = false
    /// The one-time welcome after a purchase went through (D178).
    private(set) var showsWelcome = false
    /// She saw the welcome: the sheet closes without a toast, the welcome said it.
    private(set) var hasWelcomed = false

    private let subscription: SubscriptionService
    private let legal: any LegalNoticeLibrary
    private let localization: AppLocalization
    private let toasts: ToastService?

    init(
        subscription: SubscriptionService, door: PlanDoor, legal: any LegalNoticeLibrary = BundleLegalNoticeLibrary(),
        localization: AppLocalization = InterfaceLocale.localization, toasts: ToastService? = nil
    ) {
        self.subscription = subscription
        self.door = door
        self.legal = legal
        self.localization = localization
        self.toasts = toasts
        choice = PlanPresentation(offers: subscription.offers, state: subscription.state).defaultChoice
    }

    // MARK: - Reading

    var presentation: PlanPresentation {
        PlanPresentation(offers: subscription.offers, state: subscription.state)
    }

    var state: SubscriptionState { subscription.state }
    var memberSince: Date? { subscription.memberSince }
    /// Her member card, while a plan runs.
    var membership: PlanMembership? { PlanMembership(state: state, since: memberSince) }
    var offers: [PlanOffer] { subscription.offers }
    var isLoadingOffers: Bool { subscription.isLoadingOffers }
    var offersErrorMessage: String? { subscription.offersErrorMessage }
    var chosenOffer: PlanOffer? { subscription.offer(for: choice) }
    var canBuy: Bool { chosenOffer != nil && !isBusy && state.canSubscribe }
    /// The notice on screen: the last answer, else a purchase still waiting for approval (it outlives the screen and a
    /// relaunch, so she is not left reading "No plan" and buying twice).
    var displayedNotice: Notice? { notice ?? (subscription.isPurchasePending ? .pending : nil) }
    /// A plan runs and nothing is left to show here: no purchase or restore at work, no welcome on screen. A sheet
    /// closes then (SET-07), so what she was doing goes on.
    var isSettled: Bool { subscription.hasActivePlan && !isBusy && !showsWelcome }

    // MARK: - Loading

    func load() async {
        await subscription.loadOffers()
        if !subscription.offers.isEmpty, !hasChosen || subscription.offer(for: choice) == nil {
            choice = presentation.defaultChoice
        }
    }

    func retry() {
        Task { await load() }
    }

    // MARK: - Actions

    func choose(_ period: PlanPeriod) {
        choice = period
        hasChosen = true
    }

    func buy() {
        Task { await buyAsync() }
    }

    func buyAsync() async {
        guard canBuy else { return }
        await run {
            switch try await subscription.purchase(choice) {
            case .purchased:
                showsWelcome = true
                return nil
            case .pending:
                return .pending
            case .cancelled, .nothingToRestore:
                return nil
            }
        }
    }

    func restore() {
        Task { await restoreAsync() }
    }

    func restoreAsync() async {
        await run {
            switch try await subscription.restorePurchases() {
            case .purchased: .restored
            case .nothingToRestore: .nothingToRestore
            case .pending: .pending
            case .cancelled: nil
            }
        }
    }

    func manage() {
        Task { await manageAsync() }
    }

    /// The App Store's sheet is the result; when it cannot open, nothing on screen would say so (toasts.md S44).
    func manageAsync() async {
        guard !(await subscription.manageSubscription()) else { return }
        toasts?.show(SettingsToastText.manageSubscriptionsFailed, kind: .problem)
    }

    func dismissNotice() {
        notice = nil
    }

    /// Continue on the welcome: it closes and never shows again for this purchase.
    func closeWelcome() {
        showsWelcome = false
        hasWelcomed = true
    }

    func showIncluded() {
        showsIncluded = true
    }

    // MARK: - Legal

    /// The bundled Terms or Privacy Policy in her language, in a sheet.
    func open(_ legalNotice: LegalNotice) {
        do {
            openedNotice = try legal.latest(legalNotice, localization: localization)
            legalErrorMessage = nil
        } catch {
            legalErrorMessage = String(interface: LocalizedStringResource(
                "privacy.legal.error", defaultValue: "This text could not be opened right now."
            ))
        }
    }

    func closeLegalNotice() {
        openedNotice = nil
    }

    // MARK: - Private

    private func run(_ action: () async throws -> Notice?) async {
        guard !isBusy else { return }
        isBusy = true
        notice = nil
        defer { isBusy = false }
        do {
            notice = try await action()
            announce(notice)
        } catch {
            notice = .failed
        }
    }

    /// The notice is in place; VoiceOver hears the result and the success haptic plays (toasts.md S43). A purchase has
    /// its own welcome, which VoiceOver reads and which plays the haptic.
    private func announce(_ notice: Notice?) {
        switch notice {
        case .restored: toasts?.announce(Self.restoredText, haptic: true)
        case .nothingToRestore, .pending, .failed, nil:
            break
        }
    }

    // MARK: - Texts

    static var restoredText: String {
        String(interface: LocalizedStringResource("toast.plan.restored", defaultValue: "Purchases restored"))
    }
}
