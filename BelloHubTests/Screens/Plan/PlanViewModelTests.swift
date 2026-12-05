//
//  PlanViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("PlanViewModel")
struct PlanViewModelTests {
    private func makeViewModel(
        provider: FakeSubscriptionProvider = FakeSubscriptionProvider(), door: PlanDoor = .plan
    ) async -> (PlanViewModel, SubscriptionService) {
        let service = makeSubscriptionService(provider: provider)
        await service.refreshState()
        let viewModel = PlanViewModel(subscription: service, door: door)
        await viewModel.load()
        return (viewModel, service)
    }

    @Test("Loading lists both offers and starts on the highlighted yearly plan")
    func load() async {
        let (viewModel, _) = await makeViewModel()

        #expect(viewModel.offers.count == 2)
        #expect(viewModel.choice == .yearly)
        #expect(viewModel.presentation.savingsText == "€29.89")
        #expect(viewModel.chosenOffer?.displayPrice == "€149.99")
        #expect(viewModel.canBuy)
    }

    @Test("Buying the chosen period activates the plan and opens the welcome, with no notice beside it")
    func buy() async {
        let provider = FakeSubscriptionProvider()
        let (viewModel, service) = await makeViewModel(provider: provider)
        viewModel.choose(.monthly)

        await viewModel.buyAsync()

        #expect(provider.purchases == [.monthly])
        #expect(service.hasActivePlan)
        #expect(viewModel.showsWelcome)
        #expect(viewModel.notice == nil, "the welcome says it; no second message")
        #expect(!viewModel.isSettled, "a sheet stays while the welcome shows")
        #expect(!viewModel.canBuy, "an active plan is not bought twice")
    }

    @Test("Continue closes the welcome for good; then the screen is settled and a sheet may close")
    func welcomeOnce() async {
        let (viewModel, _) = await makeViewModel(door: .registrationLimit)
        await viewModel.buyAsync()

        viewModel.closeWelcome()

        #expect(!viewModel.showsWelcome)
        #expect(viewModel.hasWelcomed)
        #expect(viewModel.isSettled)
        await viewModel.buyAsync()
        #expect(!viewModel.showsWelcome, "nothing is bought twice, so the welcome does not come back")
    }

    @Test("A restore or a cancelled sheet never opens the welcome")
    func noWelcomeWithoutPurchase() async {
        let (restored, _) = await makeViewModel(provider: FakeSubscriptionProvider(restoreOutcome: .purchased))
        await restored.restoreAsync()
        #expect(!restored.showsWelcome)
        #expect(restored.isSettled, "a restored plan closes a sheet at once")
        #expect(!restored.hasWelcomed)

        let (cancelled, _) = await makeViewModel(provider: FakeSubscriptionProvider(purchaseOutcome: .cancelled))
        await cancelled.buyAsync()
        #expect(!cancelled.showsWelcome)
        #expect(!cancelled.isSettled)
    }

    @Test("A member sees her card: the plan's period and since when she is a member")
    func membership() async {
        let provider = FakeSubscriptionProvider()
        provider.entitlementsNow = [StoreEntitlement(
            productID: FakeSubscriptionProvider.products.yearly, renewal: .subscribed, expiresAt: TestClock.days(300),
            startedAt: TestClock.days(-65)
        )]
        let (viewModel, _) = await makeViewModel(provider: provider)

        #expect(viewModel.presentation.showsMember)
        #expect(viewModel.membership?.period == .yearly)
        #expect(viewModel.membership?.since == TestClock.days(-65))
    }

    @Test("A cancelled sheet shows nothing; a pending purchase and a store failure explain themselves")
    func outcomes() async {
        let (cancelled, _) = await makeViewModel(provider: FakeSubscriptionProvider(purchaseOutcome: .cancelled))
        await cancelled.buyAsync()
        #expect(cancelled.notice == nil)

        let (pending, _) = await makeViewModel(provider: FakeSubscriptionProvider(purchaseOutcome: .pending))
        await pending.buyAsync()
        #expect(pending.notice == .pending)

        let failing = FakeSubscriptionProvider()
        failing.purchaseError = FakeStoreError()
        let (failed, _) = await makeViewModel(provider: failing)
        await failed.buyAsync()
        #expect(failed.notice == .failed)
    }

    @Test("Restore reports a plan that came back or nothing to restore")
    func restore() async {
        let (found, _) = await makeViewModel(provider: FakeSubscriptionProvider(restoreOutcome: .purchased))
        await found.restoreAsync()
        #expect(found.notice == .restored)

        let (nothing, _) = await makeViewModel()
        await nothing.restoreAsync()
        #expect(nothing.notice == .nothingToRestore)
    }

    @Test("Another door is the same screen as a sheet; a failing store gives a retry message")
    func paywallAndErrors() async {
        let failing = FakeSubscriptionProvider()
        failing.offersError = FakeStoreError()
        let (viewModel, _) = await makeViewModel(provider: failing, door: .registrationLimit)

        #expect(viewModel.mode == .paywall)
        #expect(viewModel.offers.isEmpty)
        #expect(viewModel.offersErrorMessage != nil)
        #expect(!viewModel.canBuy)

        failing.offersError = nil
        await viewModel.load()
        #expect(viewModel.offersErrorMessage == nil)
        #expect(viewModel.canBuy)
    }

    @Test("A pending purchase keeps saying so after the screen closes, until a plan arrives")
    func pendingOutlivesTheScreen() async {
        let provider = FakeSubscriptionProvider(purchaseOutcome: .pending)
        let (first, service) = await makeViewModel(provider: provider)
        await first.buyAsync()

        let reopened = PlanViewModel(subscription: service, door: .registrationLimit)
        #expect(reopened.notice == nil)
        #expect(reopened.displayedNotice == .pending)

        provider.entitlementsNow = [StoreEntitlement(
            productID: FakeSubscriptionProvider.products.yearly, renewal: .subscribed, expiresAt: TestClock.days(365)
        )]
        await service.refreshState()
        #expect(reopened.displayedNotice == nil)
        #expect(service.pendingSince == nil)
    }

    @Test("During billing retry there is nothing to buy: the way forward is Manage")
    func paymentIssueCannotBuy() async {
        let (viewModel, _) = await makeViewModel(provider: FakeSubscriptionProvider(state: .paymentIssue))
        #expect(viewModel.state == .paymentIssue)
        #expect(!viewModel.canBuy)
        #expect(viewModel.presentation.managesSubscription)
        #expect(!viewModel.presentation.showsMember)
    }

    @Test("Manage opens the store's sheet")
    func manage() async {
        let provider = FakeSubscriptionProvider(state: .active(period: .monthly, expiresAt: nil, willRenew: true))
        let (viewModel, _) = await makeViewModel(provider: provider)

        viewModel.manage()

        #expect(await Wait.until { provider.manageCount == 1 })
    }
}
